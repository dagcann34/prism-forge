package com.prismforge.app

import android.content.Context
import android.media.AudioAttributes
import android.media.AudioFormat
import android.media.AudioTrack
import android.os.Bundle
import com.google.android.gms.games.PlayGames
import com.google.android.gms.games.PlayGamesSdk
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors
import java.util.concurrent.atomic.AtomicBoolean
import java.util.concurrent.atomic.AtomicInteger

class MainActivity : FlutterActivity() {
    private val storageChannelName = "com.prismforge/storage"
    private val audioChannelName = "com.prismforge/audio"
    private val gamesChannelName = "com.prismforge/games"
    private val prefsName = "prism_forge_progress"

    // Hardened bounded audio pool (max 4 simultaneous AudioTracks -> zero AudioFlinger OOM / stall).
    private val maxConcurrentVoices = 4
    private val activeAudioVoices = AtomicInteger(0)
    private val audioExecutor = Executors.newFixedThreadPool(maxConcurrentVoices)
    private var playGamesInitialized = false

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        try {
            PlayGamesSdk.initialize(this)
            playGamesInitialized = true
        } catch (_: Throwable) {
            playGamesInitialized = false
        }
    }

    override fun onDestroy() {
        try {
            audioExecutor.shutdownNow()
        } catch (_: Throwable) {
        }
        super.onDestroy()
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val messenger = flutterEngine.dartExecutor.binaryMessenger

        // 1. Offline local progress storage (SharedPreferences — zero permissions).
        val prefs = applicationContext.getSharedPreferences(prefsName, Context.MODE_PRIVATE)
        MethodChannel(messenger, storageChannelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "read" -> {
                    val key = call.argument<String>("key")
                    if (key == null) {
                        result.error("INVALID_ARGS", "Missing key", null)
                    } else {
                        result.success(prefs.getString(key, null))
                    }
                }
                "write" -> {
                    val key = call.argument<String>("key")
                    val value = call.argument<String>("value")
                    if (key == null || value == null) {
                        result.error("INVALID_ARGS", "Missing key or value", null)
                    } else {
                        prefs.edit().putString(key, value).apply()
                        result.success(null)
                    }
                }
                else -> result.notImplemented()
            }
        }

        // 2. Offline procedural PCM playback (Bounded AudioTrack pool — zero permissions).
        MethodChannel(messenger, audioChannelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "playPcm" -> {
                    val pcm = call.argument<ByteArray>("pcm")
                    val sampleRate = call.argument<Int>("sampleRate") ?: 22050
                    if (pcm == null || pcm.isEmpty()) {
                        result.success(null)
                    } else {
                        playPcmAsync(pcm, sampleRate)
                        result.success(null)
                    }
                }
                else -> result.notImplemented()
            }
        }

        // 3. Real Native Google Play Games Services v2 Identity, Leaderboards & Achievements.
        MethodChannel(messenger, gamesChannelName).setMethodCallHandler { call, result ->
            when (call.method) {
                "getProfile" -> fetchPlayGamesProfile(interactive = false, result = result)
                "signIn" -> fetchPlayGamesProfile(interactive = true, result = result)
                "submitScore" -> {
                    val leaderboardId = call.argument<String>("leaderboardId")
                    val score = call.argument<Int>("score") ?: 0
                    if (playGamesInitialized && !leaderboardId.isNullOrBlank() && score > 0) {
                        try {
                            PlayGames.getLeaderboardsClient(this)
                                .submitScore(leaderboardId, score.toLong())
                        } catch (_: Throwable) {
                        }
                    }
                    result.success(null)
                }
                "unlockAchievement" -> {
                    val achievementId = call.argument<String>("achievementId")
                    if (playGamesInitialized && !achievementId.isNullOrBlank()) {
                        try {
                            PlayGames.getAchievementsClient(this).unlock(achievementId)
                        } catch (_: Throwable) {
                        }
                    }
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun fetchPlayGamesProfile(interactive: Boolean, result: MethodChannel.Result) {
        val disconnected = mapOf(
            "connected" to false,
            "provider" to "google_play_games",
        )
        if (!playGamesInitialized) {
            result.success(disconnected)
            return
        }

        val replied = AtomicBoolean(false)
        fun replyOnce(payload: Map<String, Any>) {
            if (replied.compareAndSet(false, true)) {
                runOnUiThread {
                    try {
                        result.success(payload)
                    } catch (_: Throwable) {
                    }
                }
            }
        }

        try {
            val signInClient = PlayGames.getGamesSignInClient(this)
            val authTask = if (interactive) signInClient.signIn() else signInClient.isAuthenticated()
            authTask.addOnCompleteListener { task ->
                val isAuth = try {
                    task.isSuccessful && task.result?.isAuthenticated() == true
                } catch (_: Throwable) {
                    false
                }
                if (!isAuth) {
                    replyOnce(disconnected)
                    return@addOnCompleteListener
                }
                try {
                    PlayGames.getPlayersClient(this).getCurrentPlayer()
                        .addOnSuccessListener { player ->
                            replyOnce(
                                mapOf(
                                    "connected" to true,
                                    "playerId" to (player?.playerId ?: ""),
                                    "displayName" to (player?.displayName ?: ""),
                                    "provider" to "google_play_games",
                                )
                            )
                        }
                        .addOnFailureListener {
                            replyOnce(
                                mapOf(
                                    "connected" to true,
                                    "playerId" to "",
                                    "displayName" to "",
                                    "provider" to "google_play_games",
                                )
                            )
                        }
                } catch (_: Throwable) {
                    replyOnce(disconnected)
                }
            }.addOnFailureListener {
                replyOnce(disconnected)
            }
        } catch (_: Throwable) {
            replyOnce(disconnected)
        }
    }

    private fun playPcmAsync(pcm: ByteArray, sampleRate: Int) {
        if (activeAudioVoices.get() >= maxConcurrentVoices) return
        if (audioExecutor.isShutdown) return
        activeAudioVoices.incrementAndGet()
        try {
            audioExecutor.execute {
                var track: AudioTrack? = null
                try {
                    val minBuf = AudioTrack.getMinBufferSize(
                        sampleRate,
                        AudioFormat.CHANNEL_OUT_MONO,
                        AudioFormat.ENCODING_PCM_16BIT
                    ).coerceAtLeast(pcm.size)

                    track = AudioTrack.Builder()
                        .setAudioAttributes(
                            AudioAttributes.Builder()
                                .setUsage(AudioAttributes.USAGE_GAME)
                                .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                                .build()
                        )
                        .setAudioFormat(
                            AudioFormat.Builder()
                                .setEncoding(AudioFormat.ENCODING_PCM_16BIT)
                                .setSampleRate(sampleRate)
                                .setChannelMask(AudioFormat.CHANNEL_OUT_MONO)
                                .build()
                        )
                        .setBufferSizeInBytes(minBuf)
                        .setTransferMode(AudioTrack.MODE_STATIC)
                        .build()

                    track.write(pcm, 0, pcm.size)
                    track.play()
                    val durationMs = ((pcm.size / 2.0) / sampleRate * 1000.0).toLong() + 45L
                    Thread.sleep(durationMs.coerceIn(40L, 1200L))
                } catch (_: Throwable) {
                    // Gracefully ignore audio focus / headless playback errors.
                } finally {
                    try {
                        track?.stop()
                        track?.release()
                    } catch (_: Throwable) {
                    }
                    activeAudioVoices.decrementAndGet()
                }
            }
        } catch (_: Throwable) {
            activeAudioVoices.decrementAndGet()
        }
    }
}

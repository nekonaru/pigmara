package com.pigmara.pigmara

import android.media.AudioAttributes
import android.media.MediaPlayer
import android.media.SoundPool
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var soundPool: SoundPool? = null
    private val soundIds = HashMap<String, Int>()
    private var musicPlayer: MediaPlayer? = null
    private var musicPrepared = false
    private var musicWanted = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        soundPool = SoundPool.Builder()
            .setMaxStreams(8)
            .setAudioAttributes(
                AudioAttributes.Builder()
                    .setUsage(AudioAttributes.USAGE_GAME)
                    .setContentType(AudioAttributes.CONTENT_TYPE_SONIFICATION)
                    .build()
            )
            .build()

        // Warm the sound cache so the first tap is not silent. SoundPool
        // decodes asynchronously, so this stays cheap on the main thread and
        // keeps soundIds owned by a single thread.
        for (name in ALLOWED_SOUNDS) {
            try {
                soundIds[name] = loadSound(name)
            } catch (_: Exception) {
                soundIds[name] = 0
            }
        }

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "pigmara/native")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "getSaveDir" -> result.success(filesDir.absolutePath)
                    "playSound" -> {
                        val name = call.argument<String>("name") ?: ""
                        playSound(name)
                        result.success(null)
                    }
                    "setMusic" -> {
                        val on = call.argument<Boolean>("on") ?: false
                        setMusic(on)
                        result.success(null)
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun loadSound(name: String): Int {
        val pool = soundPool ?: return 0
        // Stream the asset straight from the apk. WAV files are stored
        // uncompressed, so an asset file descriptor works, and a fresh
        // install can never reuse a stale or truncated cache copy.
        assets.openFd("sfx/$name.wav").use { afd ->
            return pool.load(afd, 1)
        }
    }

    private fun playSound(name: String) {
        val pool = soundPool ?: return
        if (name !in ALLOWED_SOUNDS) return
        val existing = soundIds[name]
        if (existing != null) {
            if (existing != 0) pool.play(existing, 1f, 1f, 1, 0, 1f)
            return
        }
        try {
            soundIds[name] = loadSound(name)
        } catch (_: Exception) {
            soundIds[name] = 0
        }
    }

    private fun setMusic(on: Boolean) {
        musicWanted = on
        if (on) {
            if (musicPlayer?.isPlaying == true) return
            if (musicPlayer == null) {
                try {
                    assets.openFd("music/cozy_loop.wav").use { afd ->
                        musicPlayer = MediaPlayer().apply {
                            setDataSource(
                                afd.fileDescriptor,
                                afd.startOffset,
                                afd.length,
                            )
                            isLooping = true
                            setVolume(0.5f, 0.5f)
                            setOnPreparedListener {
                                musicPrepared = true
                                if (musicWanted) it.start()
                            }
                            prepareAsync()
                        }
                    }
                } catch (_: Exception) {
                    return
                }
            } else if (musicPrepared) {
                musicPlayer?.start()
            }
        } else {
            musicPlayer?.pause()
        }
    }

    override fun onPause() {
        super.onPause()
        musicPlayer?.pause()
    }

    override fun onResume() {
        super.onResume()
        if (musicWanted && musicPrepared) musicPlayer?.start()
    }

    override fun onDestroy() {
        musicPlayer?.release()
        musicPlayer = null
        musicPrepared = false
        soundPool?.release()
        soundPool = null
        super.onDestroy()
    }

    private companion object {
        val ALLOWED_SOUNDS = setOf("tap", "pop", "match", "win", "fail", "booster", "coin")
    }
}

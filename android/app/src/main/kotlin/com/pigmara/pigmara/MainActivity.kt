package com.pigmara.pigmara

import android.media.AudioAttributes
import android.media.AudioFocusRequest
import android.media.AudioManager
import android.media.MediaPlayer
import android.media.SoundPool
import android.os.Build
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private var soundPool: SoundPool? = null
    private val soundIds = HashMap<String, Int>()
    private var musicPlayer: MediaPlayer? = null
    private var musicPrepared = false
    private var musicWanted = false
    private var focusRequest: AudioFocusRequest? = null

    private val audioManager by lazy {
        getSystemService(AUDIO_SERVICE) as AudioManager
    }

    private val focusListener = AudioManager.OnAudioFocusChangeListener { change ->
        when (change) {
            AudioManager.AUDIOFOCUS_LOSS -> {
                musicWanted = false
                musicPlayer?.pause()
            }
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT -> musicPlayer?.pause()
            AudioManager.AUDIOFOCUS_LOSS_TRANSIENT_CAN_DUCK ->
                musicPlayer?.setVolume(0.2f, 0.2f)
            AudioManager.AUDIOFOCUS_GAIN -> {
                musicPlayer?.setVolume(0.5f, 0.5f)
                if (musicWanted && musicPrepared) musicPlayer?.start()
            }
        }
    }

    private fun requestAudioFocus(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val request = AudioFocusRequest.Builder(AudioManager.AUDIOFOCUS_GAIN)
                .setAudioAttributes(
                    AudioAttributes.Builder()
                        .setUsage(AudioAttributes.USAGE_GAME)
                        .setContentType(AudioAttributes.CONTENT_TYPE_MUSIC)
                        .build()
                )
                .setOnAudioFocusChangeListener(focusListener)
                .build()
            focusRequest = request
            return audioManager.requestAudioFocus(request) ==
                AudioManager.AUDIOFOCUS_REQUEST_GRANTED
        }
        @Suppress("DEPRECATION")
        return audioManager.requestAudioFocus(
            focusListener,
            AudioManager.STREAM_MUSIC,
            AudioManager.AUDIOFOCUS_GAIN,
        ) == AudioManager.AUDIOFOCUS_REQUEST_GRANTED
    }

    private fun abandonAudioFocus() {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            focusRequest?.let { audioManager.abandonAudioFocusRequest(it) }
            focusRequest = null
        } else {
            @Suppress("DEPRECATION")
            audioManager.abandonAudioFocus(focusListener)
        }
    }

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
            if (!requestAudioFocus()) {
                musicWanted = false
                musicPlayer?.pause()
                return
            }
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
            abandonAudioFocus()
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
        abandonAudioFocus()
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

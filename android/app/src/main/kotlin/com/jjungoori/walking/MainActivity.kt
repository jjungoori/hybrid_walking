package com.jjungoori.walking

import android.os.Bundle
import android.util.Log
import com.kakao.sdk.flutter.Utility
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        try {
            val keyHash = Utility.getKeyHash(this)
            Log.i("KakaoKeyHash", keyHash)
        } catch (e: Exception) {
            Log.e("KakaoKeyHash", "Failed to get key hash", e)
        }
    }
}

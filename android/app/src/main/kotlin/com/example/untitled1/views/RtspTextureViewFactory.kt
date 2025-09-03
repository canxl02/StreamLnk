package com.example.untitled1.views

import android.content.Context
import android.view.TextureView
import android.view.View
import io.flutter.plugin.common.StandardMessageCodec
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory

class RtspTextureViewFactory(private val textureView: TextureView) : PlatformViewFactory(
    StandardMessageCodec.INSTANCE) {
    override fun create(context: Context?, id: Int, args: Any?): PlatformView {
        return object : PlatformView {
            override fun getView(): View {
                return textureView
            }

            override fun dispose() {}
        }
    }
}
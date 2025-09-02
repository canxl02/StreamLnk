package com.example.untitled1

import android.content.Context
import android.view.View
import android.view.TextureView
import io.flutter.plugin.platform.PlatformView
import io.flutter.plugin.platform.PlatformViewFactory
import io.flutter.plugin.common.StandardMessageCodec

class RtspTextureViewFactory(private val textureView: TextureView) : PlatformViewFactory(StandardMessageCodec.INSTANCE) {
    override fun create(context: Context?, id: Int, args: Any?): PlatformView {
        return object : PlatformView {
            override fun getView(): View {
                return textureView
            }

            override fun dispose() {}
        }
    }
}

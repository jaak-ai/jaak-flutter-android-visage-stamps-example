package com.example.example_visage_stamps

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import androidx.appcompat.app.AppCompatActivity
import com.jaak.stampssdk.sdk.StampsSDK
import com.jaak.stampssdk.ui.adapter.StampsListener
import dagger.hilt.android.AndroidEntryPoint

@AndroidEntryPoint
class StampsActivity : AppCompatActivity(), StampsListener {
    private lateinit var stampsSDK: StampsSDK

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        stampsSDK = StampsSDK(this, this)

        val documentType = intent.getIntExtra("documentType", 1)
        stampsSDK.startStamps(documentType)
    }

    override fun onErrorStamps(text: String) {
        val resultIntent = Intent()
        resultIntent.putExtra("error", text)
        setResult(Activity.RESULT_CANCELED, resultIntent)
        finish()
    }

    override fun onSuccessStamps(
        typeProcess: Int,
        frontOriginalUri: Uri?,
        frontCropUri: Uri?,
        backOriginalUri: Uri?,
        backCropUri: Uri?
    ) {
        val resultIntent = Intent()
        resultIntent.putExtra("typeProcess", typeProcess.toString())
        resultIntent.putExtra("frontOriginalUri", frontOriginalUri?.toString())
        resultIntent.putExtra("frontCropUri", frontCropUri?.toString())
        resultIntent.putExtra("backOriginalUri", backOriginalUri?.toString())
        resultIntent.putExtra("backCropUri", backCropUri?.toString())
        setResult(Activity.RESULT_OK, resultIntent)
        finish()
    }
}

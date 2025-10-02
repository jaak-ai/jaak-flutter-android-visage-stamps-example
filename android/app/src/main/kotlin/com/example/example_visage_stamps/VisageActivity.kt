package com.example.example_visage_stamps

import android.app.Activity
import android.content.Intent
import android.net.Uri
import android.os.Bundle
import androidx.appcompat.app.AppCompatActivity
import com.jaak.visagesdk.ui.view.VisageSDK
import com.jaak.visagesdk.ui.adapter.VisageListener
import dagger.hilt.android.AndroidEntryPoint

@AndroidEntryPoint
class VisageActivity : AppCompatActivity(), VisageListener {
    private lateinit var visageSDK: VisageSDK

    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)

        visageSDK = VisageSDK(this, this)
        visageSDK.startVisage()
    }

    override fun onErrorVisage(text: String) {
        val resultIntent = Intent()
        resultIntent.putExtra("error", text)
        setResult(Activity.RESULT_CANCELED, resultIntent)
        finish()
    }

    override fun onSuccessVisage(typeProcess: Int, uri: Uri?) {
        val resultIntent = Intent()
        resultIntent.putExtra("typeProcess", typeProcess.toString())
        resultIntent.putExtra("videoUri", uri?.toString())
        setResult(Activity.RESULT_OK, resultIntent)
        finish()
    }
}

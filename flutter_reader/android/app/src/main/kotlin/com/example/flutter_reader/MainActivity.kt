package com.example.flutter_reader

import android.content.Context
import android.hardware.usb.UsbDevice
import android.hardware.usb.UsbManager
import android.util.Base64
import com.acs.smartcard.Reader
import com.acs.smartcard.ReaderException
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {
    private lateinit var channel: MethodChannel
    private lateinit var reader: Reader

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        val usbManager = getSystemService(Context.USB_SERVICE) as UsbManager
        reader = Reader(usbManager)

        channel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "thai_id_reader/methods")
        channel.setMethodCallHandler { call, result ->
            when (call.method) {
                "listReaders" -> result.success(listReaders(usbManager))
                "readThaiIdCard" -> {
                    try {
                        val payload = readThaiIdCard(usbManager)
                        result.success(payload)
                    } catch (e: Exception) {
                        result.error("READ_ERROR", e.message, null)
                    }
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun listReaders(usbManager: UsbManager): List<Map<String, Any>> {
        return usbManager.deviceList.values.map { device ->
            mapOf(
                "id" to device.deviceName,
                "name" to "VID:${device.vendorId} PID:${device.productId}",
                "vendorId" to device.vendorId,
                "productId" to device.productId,
            )
        }
    }

    private fun readThaiIdCard(usbManager: UsbManager): Map<String, Any> {
        val device: UsbDevice = usbManager.deviceList.values.firstOrNull()
            ?: error("No USB smart-card reader found")

        reader.open(device)
        val slotNum = 0
        reader.power(slotNum, Reader.CARD_WARM_RESET)
        reader.setProtocol(slotNum, Reader.PROTOCOL_T0)

        transmit(slotNum, byteArrayOf(0x00, 0xA4.toByte(), 0x04, 0x00, 0x08, 0xA0.toByte(), 0x00, 0x00, 0x00, 0x54, 0x48, 0x00, 0x01))

        val cid = readText(slotNum, byteArrayOf(0x80.toByte(), 0xB0.toByte(), 0x00, 0x04, 0x02, 0x00, 0x0D), 0x0D)
        val person = readText(slotNum, byteArrayOf(0x80.toByte(), 0xB0.toByte(), 0x00, 0x11, 0x02, 0x00, 0xD1.toByte()), 0xD1)
        val address = readText(slotNum, byteArrayOf(0x80.toByte(), 0xB0.toByte(), 0x15, 0x79, 0x02, 0x00, 0x64), 0x64)
        val issue = readText(slotNum, byteArrayOf(0x80.toByte(), 0xB0.toByte(), 0x01, 0x67, 0x02, 0x00, 0x12), 0x12)
        val photo = readPhoto(slotNum)

        reader.close()

        val personParts = person.split("#")
        val th = personParts.getOrNull(0)?.split(" ") ?: emptyList()
        val en = personParts.getOrNull(1)?.split(" ") ?: emptyList()
        val issueParts = issue.split("#")

        return mapOf(
            "citizenId" to cid,
            "titleTh" to th.getOrNull(0).orEmpty(),
            "firstNameTh" to th.getOrNull(1).orEmpty(),
            "lastNameTh" to th.getOrNull(2).orEmpty(),
            "firstNameEn" to en.getOrNull(1).orEmpty(),
            "lastNameEn" to en.getOrNull(2).orEmpty(),
            "dateOfBirth" to en.getOrNull(3).orEmpty(),
            "gender" to en.getOrNull(4).orEmpty(),
            "address" to address,
            "issuer" to issueParts.getOrNull(0).orEmpty(),
            "issueDate" to issueParts.getOrNull(1).orEmpty(),
            "expiryDate" to issueParts.getOrNull(2).orEmpty(),
            "photoBase64" to Base64.encodeToString(photo, Base64.NO_WRAP),
        )
    }

    private fun readText(slotNum: Int, readCommand: ByteArray, length: Int): String {
        transmit(slotNum, readCommand)
        val getDataCommand = byteArrayOf(0x00, 0xC0.toByte(), 0x00, 0x00, length.toByte())
        val response = transmit(slotNum, getDataCommand)
        return String(response.copyOf(response.size - 2), charset("TIS-620")).trim()
    }

    private fun readPhoto(slotNum: Int): ByteArray {
        val chunks = mutableListOf<ByteArray>()
        for (index in 0x01..0x14) {
            val p1 = index.toByte()
            val p2 = (0x7C - index).toByte()
            transmit(slotNum, byteArrayOf(0x80.toByte(), 0xB0.toByte(), p1, p2, 0x02, 0x00, 0xFF.toByte()))
            val response = transmit(slotNum, byteArrayOf(0x00, 0xC0.toByte(), 0x00, 0x00, 0xFF.toByte()))
            chunks.add(response.copyOf(response.size - 2))
        }
        return chunks.reduce { acc, bytes -> acc + bytes }
    }

    private fun transmit(slotNum: Int, command: ByteArray): ByteArray {
        val response = ByteArray(512)
        val len: Int = reader.transmit(slotNum, command, command.size, response, response.size)
        if (len < 2) throw ReaderException("Invalid APDU response")
        return response.copyOf(len)
    }
}

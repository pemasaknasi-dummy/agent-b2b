import 'package:flutter/material.dart';

class SuccessFamilyCommunityForm extends StatelessWidget {
  const SuccessFamilyCommunityForm({super.key});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        FocusScope.of(context).unfocus();
      },
      child: Scaffold(
        backgroundColor: const Color(0xffF3F4F6),
        appBar: AppBar(
          elevation: 0,
          backgroundColor: Colors.white,
          centerTitle: true,
          title: Text(
            "Atur Liburan Sesukamu",
            style: const TextStyle(
                color: Colors.black, fontWeight: FontWeight.bold, fontSize: 16),
          ),
          leading: IconButton(
            icon: const Icon(Icons.arrow_back, color: Colors.black),
            onPressed: () => Navigator.pop(context),
          ),
        ),

        body: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              //* Top Header Content
              Container(
                margin: EdgeInsets.only(top: 10, left: 16, right: 16),
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      "Mantap! Permintaan kamu sudah kami terima tim kami lagi siap-siap buat hubungi kamu! 🔥",
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 16),

                    const Text(
                      "Hore! Formulir private trip kamu sudah masuk ke sistem kami 🎉, Tim Travel Consultant kami bakal segera menghubungi Kakak buat bantu nyusun trip impianmu. Makasih banyak sudah sabar menunggu petualangan seru tinggal selangkah lagi! 🌿✈️",
                      style: TextStyle(fontSize: 14),
                    ),
                  ],
                ),
              ),

              Container(
                margin: EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pushReplacementNamed(context, "/");
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xff2D90FF),
                      padding: const EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: const Text(
                      "Kembali ke Halaman Utama",
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.white),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
// import 'package:travel_buddies_apps/widgets/affiliate_registration.dart';

class Affiliate extends StatefulWidget {
  const Affiliate({super.key});

  @override
  State<Affiliate> createState() => _AffiliateState();
}

class _AffiliateState extends State<Affiliate> {
  // final Set<int> _expandedFaq = {0, 1, 2, 3};
 
  // final List<_FaqData> _faqs = const [
  //   _FaqData(
  //     question: "Bagaimana cara melacak pendapatan saya?",
  //     answer:
  //         "Kamu bisa memantau semua metrik performa termasuk klik, pemesanan, dan komisi melalui dashboard afiliasi.",
  //   ),
  //   _FaqData(
  //     question: "Apakah saya mendapat komisi untuk pemesanan yang dibatalkan?",
  //     answer:
  //         "Komisi hanya dibayarkan untuk pemesanan yang berhasil dan tidak dibatalkan.",
  //   ),
  //   _FaqData(
  //     question: "Kapan saya akan menerima komisi?",
  //     answer:
  //         "Pembayaran diproses setiap minggu berdasarkan pemesanan yang telah selesai.",
  //   ),
  //   _FaqData(
  //     question: "Platform media sosial apa saja yang didukung?",
  //     answer:
  //         "Kami mendukung afiliasi dari Instagram, TikTok, YouTube, Twitter, dan platform media sosial lainnya. Kamu bisa membagikan link afiliasi di mana saja.",
  //   ),
  // ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.black),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          "Affiliate Program",
          style: TextStyle(
            color: Colors.black,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1.0),
          child: Container(color: Colors.grey.shade300, height: 1),
        ),
      ),
      body: Center(
        child: 
          SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            child: Column(
              children: [
                //* Hero Banner
                Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                  child: Column(
                    children: [
                      //* Image Banner
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
                        child: Image.asset(
                          "assets/affiliate_banner.webp", height: 140,
                        ),
                      ),
                      const SizedBox(height: 12),

                      //* Title
                      const Text(
                        "Coming Soon",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          height: 1.35,
                        ),
                      ),
                      const SizedBox(height: 12),

                      //* Subtitle
                      Text(
                        "Travel Buddies Affiliate Program sedang dalam tahap pengembangan, stay tune buddies!",
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.black,
                          height: 1.6,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

        // Column(
        //   children: [
        //     //* Hero Banner
        //     Container(
        //       width: double.infinity,
        //       color: const Color(0xFF1A6FD4),
        //       padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
        //       child: Column(
        //         children: [
        //           //* Badge
        //           Container(
        //             padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 5),
        //             decoration: BoxDecoration(
        //               color: const Color(0xFFE8550A),
        //               borderRadius: BorderRadius.circular(999),
        //             ),
        //             child: const Text(
        //               "Affiliate Program",
        //               style: TextStyle(
        //                 color: Colors.white,
        //                 fontSize: 12,
        //                 fontWeight: FontWeight.w500,
        //               ),
        //             ),
        //           ),
        //           const SizedBox(height: 16),

        //           //* Title
        //           const Text(
        //             "Bagikan Inspirasi Perjalanan, dan Nikmati Keuntungannya",
        //             textAlign: TextAlign.center,
        //             style: TextStyle(
        //               color: Colors.white,
        //               fontSize: 22,
        //               fontWeight: FontWeight.bold,
        //               height: 1.35,
        //             ),
        //           ),
        //           const SizedBox(height: 12),

        //           //* Subtitle
        //           Text(
        //             "Bagikan pengalaman perjalanan luar biasa dan dapatkan komisi setiap kali seseorang memesan trip melalui link afiliasi kamu.",
        //             textAlign: TextAlign.center,
        //             style: TextStyle(
        //               color: Colors.white,
        //               height: 1.6,
        //             ),
        //           ),
        //           const SizedBox(height: 24),

        //           //* CTA Button
        //           ElevatedButton.icon(
        //             onPressed: () {
        //               Navigator.push(
        //                 context,
        //                 MaterialPageRoute(
        //                   builder: (context) => const AffiliateRegistration(),
        //                 ),
        //               );
        //             },
        //             icon: const SizedBox.shrink(),
        //             label: Row(
        //               mainAxisSize: MainAxisSize.min,
        //               children: const [
        //                 Text(
        //                   "Bergabung Sekarang",
        //                   style: TextStyle(
        //                     color: Colors.white,
        //                     fontSize: 14,
        //                   ),
        //                 ),
        //                 SizedBox(width: 8),
        //                 Icon(Icons.arrow_forward,
        //                     color: Colors.white, size: 16),
        //               ],
        //             ),
        //             style: ElevatedButton.styleFrom(
        //               backgroundColor: const Color(0xFF25A6DD),
        //               foregroundColor: Colors.white,
        //               shape: RoundedRectangleBorder(
        //                 borderRadius: BorderRadius.circular(12),
        //               ),
        //               padding: const EdgeInsets.symmetric(
        //                   horizontal: 24, vertical: 10),
        //             ),
        //           ),
        //         ],
        //       ),
        //     ),

        //     //* Steps Section
        //     Container(
        //       padding: const EdgeInsets.all(20),
        //       decoration: BoxDecoration(
        //         color: Colors.white,
        //       ),
        //       child: Column(
        //         children: [
        //           const Text(
        //             "Maksimalkan Pendapatanmu dengan Program Afiliasi Travel Buddies",
        //             textAlign: TextAlign.center,
        //             style: TextStyle(
        //               fontSize: 16,
        //               fontWeight: FontWeight.bold,
        //               height: 1.4,
        //             ),
        //           ),
        //           const SizedBox(height: 24),

        //           //* Timeline steps
        //           _buildTimeline(steps: [
        //             _StepData(
        //               title: "Daftar",
        //               description:
        //                   "Dapatkan info promo terbaru dan penawaran eksklusif dari kami.",
        //             ),
        //             _StepData(
        //               title: "Promosikan tautan affiliate",
        //               description:
        //                   "Promosikan Produk Travel Buddies dengan mudah",
        //             ),
        //             _StepData(
        //               title: "Dapatkan Komisi",
        //               description:
        //                   "Dapatkan reward untuk setiap pemesanan yang berhasil melalui link referral kamu.",
        //             ),
        //           ]),
        //         ],
        //       ),
        //     ),

        //     //* Why Join Section
        //     Container(
        //       padding: const EdgeInsets.all(20),
        //       decoration: BoxDecoration(
        //         color: Colors.white,
        //       ),
        //       child: Column(
        //         children: [
        //           const Text(
        //             "Kenapa Gabung Program Afiliasi Travel Buddies?",
        //             textAlign: TextAlign.center,
        //             style: TextStyle(
        //               fontSize: 16,
        //               fontWeight: FontWeight.bold,
        //               height: 1.4,
        //             ),
        //           ),
        //           const SizedBox(height: 8),
        //           Text(
        //             "Baik kamu content creator, pemilik website, atau mengelola platform cashback, Program Afiliasi kami membantu kamu mendapatkan penghasilan lebih. Nikmati komisi kompetitif, keuntungan eksklusif, dan integrasi yang mudah.",
        //             textAlign: TextAlign.center,
        //             style: TextStyle(
        //               fontSize: 13,
        //               color: Colors.black,
        //               height: 1.6,
        //             ),
        //           ),
        //           const SizedBox(height: 20),

        //           _buildBenefitCard(
        //             icon: Icons.bar_chart_rounded,
        //             title: "Komisi Kompetitif",
        //             description:
        //                 "Dapatkan hingga 10% komisi untuk setiap pemesanan trip yang berhasil melalui link afiliasi kamu.",
        //           ),
        //           const SizedBox(height: 12),
        //           _buildBenefitCard(
        //             icon: Icons.star_outline_rounded,
        //             title: "Keuntungan Eksklusif",
        //             description:
        //                 "Akses promo spesial, penawaran early-bird, dan deal eksklusif khusus afiliasi.",
        //           ),
        //           const SizedBox(height: 12),
        //           _buildBenefitCard(
        //             icon: Icons.support_agent,
        //             title: "Dukungan Khusus",
        //             description:
        //                 "Tim support afiliasi kami selalu siap membantu kamu memaksimalkan pendapatan.",
        //           ),
        //         ],
        //       ),
        //     ),

        //     //* Bottom CTA
        //     Container(
        //       padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
        //       decoration: BoxDecoration(
        //         color: Colors.white,
        //       ),
        //       child: SizedBox(
        //         width: double.infinity,
        //         height: 52,
        //         child: ElevatedButton(
        //           onPressed: () {
        //             Navigator.push(
        //               context,
        //               MaterialPageRoute(
        //                 builder: (context) => const AffiliateRegistration(),
        //               ),
        //             );
        //           },
        //           style: ElevatedButton.styleFrom(
        //             backgroundColor: const Color(0xFF25A6DD),
        //             foregroundColor: Colors.white,
        //             shape: RoundedRectangleBorder(
        //               borderRadius: BorderRadius.circular(12),
        //             ),
        //             elevation: 0,
        //           ),
        //           child: Row(
        //             mainAxisSize: MainAxisSize.min,
        //             children: const [
        //               Text(
        //                 "Gabung Sekarang",
        //                 style: TextStyle(
        //                   color: Colors.white,
        //                   fontSize: 16,
        //                   fontWeight: FontWeight.bold,
        //                 ),
        //               ),
        //               SizedBox(width: 8),
        //               Icon(Icons.arrow_forward,
        //                   color: Colors.white, size: 18),
        //             ],
        //           ),
        //         ),
        //       ),
        //     ),

        //     //* FAQ
        //     Container(
        //       padding: const EdgeInsets.fromLTRB(16, 0, 16, 40),
        //       decoration: BoxDecoration(
        //         color: Colors.white,
        //       ),
        //       child: Column(
        //         crossAxisAlignment: CrossAxisAlignment.start,
        //         children: [
        //           const Text(
        //             "Pertanyaan yang Sering Diajukan",
        //             style: TextStyle(
        //               fontSize: 18,
        //               fontWeight: FontWeight.bold,
        //             ),
        //           ),
        //           const SizedBox(height: 8),
        //           Text(
        //             "Baik kamu content creator, pemilik website, atau mengelola platform cashback, Program Afiliasi kami membantu kamu mendapatkan penghasilan lebih. Nikmati komisi kompetitif, keuntungan eksklusif, dan integrasi yang mudah.",
        //             style: TextStyle(
        //               fontSize: 13,
        //               color: Colors.grey.shade600,
        //               height: 1.6,
        //             ),
        //           ),
        //           const SizedBox(height: 16),
 
        //           //* FAQ cards
        //           ...List.generate(_faqs.length, (i) {
        //             final isExpanded = _expandedFaq.contains(i);
        //             return Container(
        //               margin: const EdgeInsets.only(bottom: 12),
        //               decoration: BoxDecoration(
        //                 color: Colors.white,
        //               borderRadius: BorderRadius.circular(12),
        //                 boxShadow: [
        //                   BoxShadow(
        //                     color: Colors.black.withOpacity(0.12),
        //                     blurRadius: 8,
        //                     offset: const Offset(0, 2),
        //                   ),
        //                 ],
        //               ),
        //               child: _buildFaqCard(
        //                 data: _faqs[i],
        //                 isExpanded: isExpanded,
        //                 onToggle: () => setState(() {
        //                   if (isExpanded) {
        //                     _expandedFaq.remove(i);
        //                   } else {
        //                     _expandedFaq.add(i);
        //                   }
        //                 }),
        //               ),
        //             );
        //           }),
        //         ],
        //       ),
        //     ),
        //   ],
        // ),
      ),
    );
  }

  // FAQ Card
  // Widget _buildFaqCard({
  //   required _FaqData data,
  //   required bool isExpanded,
  //   required VoidCallback onToggle,
  // }) {
  //   return Container(
  //     decoration: BoxDecoration(
  //       color: Colors.white,
  //       borderRadius: BorderRadius.circular(14),
  //       border: Border.all(color: Colors.grey.shade200),
  //     ),
  //     child: Column(
  //       crossAxisAlignment: CrossAxisAlignment.start,
  //       children: [
  //         //* Header: question + toggle icon
  //         Padding(
  //           padding: const EdgeInsets.fromLTRB(16, 16, 12, 0),
  //           child: Row(
  //             crossAxisAlignment: CrossAxisAlignment.start,
  //             children: [
  //               Expanded(
  //                 child: Text(
  //                   data.question,
  //                   style: const TextStyle(
  //                     fontSize: 15,
  //                     fontWeight: FontWeight.bold,
  //                     height: 1.4,
  //                   ),
  //                 ),
  //               ),
  //               const SizedBox(width: 8),
  //               GestureDetector(
  //                 onTap: onToggle,
  //                 child: Padding(
  //                   padding: const EdgeInsets.only(top: 2),
  //                   child: Icon(
  //                     isExpanded ? Icons.close : Icons.add,
  //                     size: 20,
  //                     color: Colors.black87,
  //                   ),
  //                 ),
  //               ),
  //             ],
  //           ),
  //         ),
 
  //         //* Answer (visible when expanded)
  //         AnimatedCrossFade(
  //           firstChild: Padding(
  //             padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
  //             child: Text(
  //               data.answer,
  //               style: TextStyle(
  //                 fontSize: 14,
  //                 color: Colors.grey.shade600,
  //                 height: 1.6,
  //               ),
  //             ),
  //           ),
  //           secondChild: const SizedBox(height: 16),
  //           crossFadeState: isExpanded
  //               ? CrossFadeState.showFirst
  //               : CrossFadeState.showSecond,
  //           duration: const Duration(milliseconds: 200),
  //         ),
  //       ],
  //     ),
  //   );
  // }

  // Timeline builder
  // Widget _buildTimeline({required List<_StepData> steps}) {
  //   return Row(
  //     crossAxisAlignment: CrossAxisAlignment.start,
  //     children: [
  //       //* Left: dots + dashed line
  //       SizedBox(
  //         width: 24,
  //         child: Column(
  //           children: List.generate(steps.length, (i) {
  //             final isLast = i == steps.length - 1;
  //             return Column(
  //               children: [
  //                 _dot(),
  //                 if (!isLast)
  //                   Container(
  //                     width: 2,
  //                     height: 115,
  //                     margin: const EdgeInsets.symmetric(vertical: 4),
  //                     child: CustomPaint(painter: _DashedLinePainter()),
  //                   ),
  //               ],
  //             );
  //           }),
  //         ),
  //       ),
  //       const SizedBox(width: 12),

  //       //* Right: step cards
  //       Expanded(
  //         child: Column(
  //           children: List.generate(steps.length, (i) {
  //             final isLast = i == steps.length - 1;
  //             return Padding(
  //               padding: EdgeInsets.only(bottom: isLast ? 0 : 20),
  //               child: Container(
  //                 width: double.infinity,
  //                 padding: const EdgeInsets.all(14),
  //                 decoration: BoxDecoration(
  //                   color: Colors.blue.shade50,
  //                   borderRadius: BorderRadius.circular(12),
  //                 ),
  //                 child: Column(
  //                   crossAxisAlignment: CrossAxisAlignment.start,
  //                   children: [
  //                     Text(
  //                       steps[i].title,
  //                       style: const TextStyle(
  //                         fontWeight: FontWeight.bold,
  //                         fontSize: 15,
  //                       ),
  //                     ),
  //                     const SizedBox(height: 4),
  //                     Text(
  //                       steps[i].description,
  //                       style: TextStyle(
  //                         fontSize: 13,
  //                         color: Colors.black87,
  //                         height: 1.5,
  //                       ),
  //                     ),
  //                   ],
  //                 ),
  //               ),
  //             );
  //           }),
  //         ),
  //       ),
  //     ],
  //   );
  // }

//   Widget _dot() {
//     return Container(
//       width: 12,
//       height: 12,
//       decoration: const BoxDecoration(
//         color: Color(0xFFE8550A),
//         shape: BoxShape.circle,
//       ),
//     );
//   }

//   // Benefit card
//   Widget _buildBenefitCard({
//     required IconData icon,
//     required String title,
//     required String description,
//   }) {
//     return Container(
//       padding: const EdgeInsets.all(14),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(12),
//         border: Border.all(color: Colors.grey.shade300),
//       ),
//       child: Row(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Container(
//             width: 40,
//             height: 40,
//             decoration: BoxDecoration(
//               color: const Color(0xFF25A6DD),
//               borderRadius: BorderRadius.circular(10),
//             ),
//             child: Icon(icon, color: Colors.white, size: 25),
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: const TextStyle(
//                     fontWeight: FontWeight.bold,
//                     fontSize: 14,
//                     color: Color(0xFF1A6FD4),
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   description,
//                   style: TextStyle(
//                     fontSize: 13,
//                     color: Colors.grey.shade600,
//                     height: 1.5,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ],
//       ),
//     );
//   }
}

// Data mode
// class _StepData {
//   final String title;
//   final String description;
//   const _StepData({required this.title, required this.description});
// }

// class _FaqData {
//   final String question;
//   final String answer;
//   const _FaqData({required this.question, required this.answer});
// }

// Dashed line painter
// class _DashedLinePainter extends CustomPainter {
//   @override
//   void paint(Canvas canvas, Size size) {
//     final paint = Paint()
//       ..color = const Color(0xFFE8550A)
//       ..strokeWidth = 2
//       ..style = PaintingStyle.stroke;

//     const dashHeight = 5.0;
//     const dashSpace = 4.0;
//     double startY = 0;

//     while (startY < size.height) {
//       canvas.drawLine(
//         Offset(size.width / 2, startY),
//         Offset(size.width / 2, startY + dashHeight),
//         paint,
//       );
//       startY += dashHeight + dashSpace;
//     }
//   }

//   @override
//   bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
// }
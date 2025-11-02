class Product {
  String id;
  String tensp;
  String loaisp;
  double gia;
  String hinhAnh;

  Product({
    required this.id,
    required this.tensp,
    required this.loaisp,
    required this.gia,
    required this.hinhAnh,
  });

  //chuyển từ firebase thành objects
  factory Product.fromFirestore(Map<String, dynamic> data, String documentId) {
    return Product(
      id: documentId,
      tensp: data['tensp'],
      loaisp: data['loaisp'],
      gia: data['gia'].toDouble(),
      hinhAnh: data['hinhAnh'],
    );
  }

  // //chuyển thành map để lưu firebase
  // Map<String, dynamic> toMap() {
  //   return {
  //     'tensp': tensp,
  //     'loaisp': loaisp,
  //     'gia': gia,
  //     'hinhAnh': hinhAnh,
  //   };
  // }
}

import 'dart:io';
import 'package:flutter/material.dart';
import '../model/Product.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'dart:convert'; // <-- thêm cái này
import 'package:http/http.dart' as http;

class ProductService {
  final CollectionReference productsCollection =
  FirebaseFirestore.instance.collection('products');

  // Lấy danh sách sản phẩm từ Firestore
  Stream<List<Product>> getProducts() {
    return productsCollection.snapshots().map((snapshot) {
      return snapshot.docs
          .where((doc) => doc.exists && doc.data() != null)
          .map((doc) => Product.fromFirestore(doc.data() as Map<String, dynamic>, doc.id))
          .toList();
    });
  }

  //-----add-------
  Future<void> addProduct(Product product) async {
    String imgURL = product.hinhAnh;

    if (product.hinhAnh.isNotEmpty && File(product.hinhAnh).existsSync()) {
      imgURL = await uploadImg(File(product.hinhAnh)) ?? '';
    }

    await productsCollection.add({
      'tensp': product.tensp,
      'loaisp': product.loaisp,
      'gia': product.gia,
      'hinhAnh': imgURL,
    });
  }

  //----update----
  Future<void> updateProduct(String productId, Product product) async {
    String imgURL = product.hinhAnh;

    if (product.hinhAnh.isNotEmpty && File(product.hinhAnh).existsSync()) {
      imgURL = await uploadImg(File(product.hinhAnh)) ?? product.hinhAnh;
    }

    await productsCollection.doc(productId).update({
      'tensp': product.tensp,
      'loaisp': product.loaisp,
      'gia': product.gia,
      'hinhAnh': imgURL,
    });
  }

  //-----delete----
  Future<void> deleteProduct(String productId) async {
    await productsCollection.doc(productId).delete();
  }

  Future<String?> uploadImg(File imageFile) async {
    try {
      // Kiểm tra nếu file tồn tại
      if (!await imageFile.exists()) {
        print("Lỗi: File ảnh không tồn tại!");
        return null;
      }

      // Đọc ảnh dưới dạng byte
      final imageBytes = await imageFile.readAsBytes();

      // URL và cấu hình Cloudinary API
      final cloudinaryUrl = Uri.parse('https://api.cloudinary.com/v1_1/dtjywepu3/image/upload');
      final uploadPreset = 'midterm';  // Đặt preset tải lên Cloudinary

      // Gửi yêu cầu tải lên Cloudinary
      var request = http.MultipartRequest('POST', cloudinaryUrl)
        ..fields['upload_preset'] = uploadPreset
        ..files.add(http.MultipartFile.fromBytes('file', imageBytes, filename: imageFile.path.split('/').last));

      var response = await request.send();

      if (response.statusCode == 200) {
        final responseData = await http.Response.fromStream(response);
        final Map<String, dynamic> data = Map<String, dynamic>.from(jsonDecode(responseData.body));
        String imageUrl = data['secure_url']; // Lấy URL ảnh đã tải lên Cloudinary
        print("Tải ảnh thành công: $imageUrl");
        return imageUrl;
      } else {
        print("Lỗi khi tải lên Cloudinary: ${response.statusCode}");
        return null;
      }
    } catch (e) {
      print("Lỗi tải ảnh: $e");
      return null;
    }
  }

}
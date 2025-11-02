import 'package:flutter/material.dart';
import 'package:midterm/model/Product.dart';
import '../custom/Product_Card.dart';
import '../custom/ProductDialog.dart';
import '../services/ProductService.dart';
import '../custom/Appbar.dart';

class HomePage extends StatefulWidget {
  const HomePage({Key? key}) : super(key: key);

  @override
  _HomePageScreen createState() => _HomePageScreen();
}

class _HomePageScreen extends State<HomePage>{
  final ProductService _productService = ProductService();

  @override 
  Widget build(BuildContext context){
    return Scaffold(
      appBar: Appbar(title: "Trang chủ"),
      // list sản phẩm
      body: StreamBuilder<List<Product>>(
          stream: _productService.getProducts(),
          builder: (context, snapshot){
            //nếu đang tải
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return Center(child: Text("Lỗi khi lấy dữ liệu!"));
            }
            if (!snapshot.hasData || snapshot.data!.isEmpty) {
              return Center(child: Text("Chưa có sản phẩm nào!"));
            }

            final products = snapshot.data!;

            return ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: products.length,
              itemBuilder: (context, index) {
                final product = products[index];

                return ProductCard(
                  product: product,
                  onEdit: () => _editProduct(product),
                  onDelete: () => _deleteProduct(product.id),
                );
              },
            );
          }
      ),
      floatingActionButton: FloatingActionButton(
          onPressed: _addProduct,
        backgroundColor: Color(0xFF990066),
        child: const Icon(Icons.add, color: Colors.white,),
      ),
    );
  }

  //---gọi dialog thêm sản phẩm----
  void _addProduct() {
    showDialog(
      context: context,
      builder: (dialogContext) => ProductDialog(
        rootContext: context,
        onSave: (name, cate, price, img) async {
          await _productService.addProduct(
              Product(id: '', tensp: name, loaisp: cate, gia: price, hinhAnh: img?.path ?? '')
          );
        },
        onSuccess: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Thêm thành công!'), backgroundColor: Colors.greenAccent),
          );
        },
      ),
    );
  }


  //---gọi dialog sửa sản phẩm----
  void _editProduct(Product product) {
    showDialog(
      context: context,
      builder: (dialogContext) => ProductDialog(
        rootContext: context,
        productId: product.id,
        tensp: product.tensp,
        loaisp: product.loaisp,
        gia: product.gia,
        hinhAnh: product.hinhAnh,
        onSave: (name, cate, price, img) async {
          await _productService.updateProduct(
              product.id,
              Product(id: product.id, tensp: name, loaisp: cate, gia: price, hinhAnh: img?.path ?? product.hinhAnh)
          );
        },
        onSuccess: () {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Cập nhật thành công!'), backgroundColor: Colors.greenAccent),
          );
        },
      ),
    );
  }

  void _deleteProduct(String productId) async {
    bool confirmDelete = await showDeleteConfirmationDialog(context);
    if (confirmDelete) {
      await _productService.deleteProduct(productId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Sản phẩm đã được xóa'),backgroundColor: Colors.greenAccent),
      );
    }
  }

  Future<bool> showDeleteConfirmationDialog(BuildContext context) async {
    return await showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Xác nhận xoá'),
        content: Text('Bạn có chắc chắn muốn xoá không?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text('Hủy'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text('Xóa', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    ) ?? false;
  }
}
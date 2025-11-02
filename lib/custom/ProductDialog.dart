import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

class ProductDialog extends StatefulWidget{
  final BuildContext rootContext;
  final String? productId;
  final String tensp;
  final String loaisp;
  final double gia;
  final String? hinhAnh;
  final Function(String,String, double, File?) onSave;
  final VoidCallback onSuccess; // Callback để báo về HomePage

  const ProductDialog({
    Key? key,
    required this.rootContext,
    this.productId,
    this.tensp = "",
    this.loaisp = "",
    this.gia = 0,
    this.hinhAnh,
    required this.onSave,
    required this.onSuccess,
  }) : super(key: key);

  @override
  _ProductDialogState createState() => _ProductDialogState();
}


class _ProductDialogState extends State<ProductDialog> {
  late TextEditingController nameController;
  late TextEditingController priceController;
  late TextEditingController categoryController;
  File? _selectedImage;

  @override
  void initState() {
    super.initState();
    nameController = TextEditingController(text: widget.tensp);
    categoryController = TextEditingController(text: widget.loaisp);
    priceController = TextEditingController(text: widget.gia.toString());
  }

  //----hàm chọn ảnh-----
  Future<void> _pickImage() async{
    final pickedFile = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (pickedFile != null) {
      setState(() {
        _selectedImage = File(pickedFile.path);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.productId == null ? "Thêm Sản Phẩm" : "Cập Nhật Sản Phẩm"),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
                controller: nameController,
                decoration: const InputDecoration(
                    labelText: "Tên sản phẩm"
                )
            ),
            TextField(
                controller: categoryController,
                decoration: const InputDecoration(
                    labelText: "Loại hàng"
                )
            ),
            TextField(
                controller: priceController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                    labelText: "Giá sản phẩm")
            ),
            const SizedBox(height: 10),

            if (widget.hinhAnh != null && widget.hinhAnh!.isNotEmpty && _selectedImage == null)
              Image.network(widget.hinhAnh!, height: 100, width: 100, fit: BoxFit.cover)
            else if (_selectedImage != null)
              Image.file(_selectedImage!, height: 100, width: 100, fit: BoxFit.cover)
            else
              const Text("Chưa có ảnh nào được upload!", style: TextStyle(fontSize: 14, color: Colors.grey)),


            const SizedBox(height: 10),

            ElevatedButton(onPressed: _pickImage, child: const Text("Chọn ảnh")),
            const SizedBox(height: 10),

            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.purple),
                onPressed: _saveProduct,
                child: const Text("Lưu", style: TextStyle(color: Colors.white),)
            ),
          ],
        ),
      ),
    );
  }

  //-------save-------
  void _saveProduct(){
    double? gia = double.tryParse(priceController.text.trim());

    if (nameController.text.isEmpty || categoryController.text.isEmpty || gia == null) {
      showSnackbar(context, "Vui lòng nhập đầy đủ thông tin!");
      return;
    }
    if (gia <=0) {
      showSnackbar(context, "Giá sản phẩm không hợp lệ!");
      return;
    }

    widget.onSave(nameController.text, categoryController.text,gia, _selectedImage);
    widget.onSuccess();

    Navigator.pop(context);
  }


  void showSnackbar(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
        duration: const Duration(seconds: 2),
      ),
    );
  }

}
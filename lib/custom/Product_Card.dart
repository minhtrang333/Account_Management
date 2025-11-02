import 'package:flutter/material.dart';
import '../model/Product.dart';

class ProductCard extends StatelessWidget {
  final Product product;
  final VoidCallback onDelete;
  final VoidCallback onEdit;

  const ProductCard({
    Key? key,
    required this.product,
    required this.onDelete,
    required this.onEdit,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
      child: ListTile(
        leading: CircleAvatar(
          backgroundImage: NetworkImage(product.hinhAnh),
        ),
        title: Text(
            "${product.tensp}",
            style: TextStyle(
                fontWeight: FontWeight.bold
            )
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Loại hàng: ${product.loaisp}"),
            Text(
                "Giá: ${product.gia} VND",
                style: TextStyle(
                    color: Colors.redAccent
                )
            ),
          ],
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(icon: Icon(Icons.edit, color: Colors.grey), onPressed: onEdit),
            IconButton(icon: Icon(Icons.delete, color: Colors.red), onPressed: onDelete),
          ],
        ),
      ),
    );
  }
}

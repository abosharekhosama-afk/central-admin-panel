import 'package:admin_store_app/core/common/widgets/curved_edges/curved_edget.dart';
import 'package:flutter/cupertino.dart';

class TCuvedEdgeWidget extends StatelessWidget {
  const TCuvedEdgeWidget({super.key, this.child});

  final Widget? child;
  @override
  Widget build(BuildContext context) {
    return ClipPath(clipper: TCustomCurvedEdges(), child: child);
  }
}

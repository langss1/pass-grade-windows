
import 'package:flutter/material.dart';

extension GradientOpacity on Gradient {
  Gradient withOpacity(double opacity) {
    if (this is LinearGradient) {
      final lg = this as LinearGradient;
      return LinearGradient(
        colors: lg.colors.map((c) => c.withOpacity(opacity)).toList(),
        stops: lg.stops,
        begin: lg.begin,
        end: lg.end,
      );
    }
    return this;
  }
  
  LinearGradient scale(double opacity) {
     if (this is LinearGradient) {
      final lg = this as LinearGradient;
      return LinearGradient(
        colors: lg.colors.map((c) => c.withOpacity(opacity)).toList(),
         begin: lg.begin,
         end: lg.end,
      );
    }
    return this as LinearGradient;
  }
}

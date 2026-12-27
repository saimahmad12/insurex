import 'package:flutter/material.dart';

import '../../../auth/domain/entities/seller_registration.dart';

extension InsuranceCategoryIcon on InsuranceCategory {
  IconData get icon => switch (this) {
    InsuranceCategory.health => Icons.favorite_border_rounded,
    InsuranceCategory.life => Icons.volunteer_activism_outlined,
    InsuranceCategory.vehicle => Icons.directions_car_outlined,
    InsuranceCategory.property => Icons.home_work_outlined,
    InsuranceCategory.travel => Icons.flight_takeoff_rounded,
    InsuranceCategory.agriculture => Icons.agriculture_outlined,
  };
}

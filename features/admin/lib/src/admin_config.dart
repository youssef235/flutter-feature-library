import 'domain/entities/admin_collection.dart';

const _name = AdminField(key: 'name', label: 'الاسم', required: true);
const _icon = AdminField(
  key: 'iconKey',
  label: 'الأيقونة',
  type: AdminFieldType.icon,
);
const _image = AdminField(
  key: 'imageUrl',
  label: 'الصورة',
  type: AdminFieldType.image,
);
const _published = AdminField(
  key: 'published',
  label: 'ظاهر في التطبيق',
  type: AdminFieldType.toggle,
);
const _position = AdminField(
  key: 'position',
  label: 'الترتيب',
  type: AdminFieldType.number,
);
const _description = AdminField(
  key: 'description',
  label: 'الوصف',
  type: AdminFieldType.multiline,
);

/// Mount-time configuration (rule 9). Mirrors module.yaml.
final class AdminConfig {
  const AdminConfig({
    this.allowImageUrlEntry = true,
    this.collections = defaultCollections,
    this.contentNotice,
  });

  /// Lets the admin paste an image URL besides uploading a file.
  final bool allowImageUrlEntry;

  /// What the dashboard manages. Collection ids and field keys match the
  /// backend admin API (`/admin/apps/{appId}/{collection}`).
  final List<AdminCollection> collections;

  /// A line shown above the lists, e.g. that content is still shared by
  /// every app. Null shows nothing.
  final String? contentNotice;

  static const List<AdminCollection> defaultCollections = [
    AdminCollection(
      id: 'store-categories',
      label: 'أقسام المتجر',
      subtitleKey: 'subtitle',
      readOnlyKeys: {'productCount', 'updatedAt'},
      fields: [
        _name,
        AdminField(key: 'subtitle', label: 'وصف قصير'),
        _icon,
        _image,
        _position,
        _published,
      ],
    ),
    AdminCollection(
      id: 'products',
      label: 'منتجات المتجر',
      subtitleKey: 'brand',
      readOnlyKeys: {
        'discountPercent',
        'rating',
        'ratingCount',
        'soldCount',
        'updatedAt',
      },
      fields: [
        AdminField(
          key: 'categoryId',
          label: 'القسم',
          type: AdminFieldType.reference,
          required: true,
          refCollection: 'store-categories',
        ),
        _name,
        AdminField(key: 'brand', label: 'الماركة'),
        _description,
        AdminField(
          key: 'price',
          label: 'السعر',
          type: AdminFieldType.number,
          required: true,
        ),
        AdminField(
          key: 'oldPrice',
          label: 'السعر قبل الخصم',
          type: AdminFieldType.number,
        ),
        AdminField(key: 'isNew', label: 'جديد', type: AdminFieldType.toggle),
        _image,
        _published,
      ],
    ),
    AdminCollection(
      id: 'restaurants',
      label: 'المطاعم',
      subtitleKey: 'cuisines',
      readOnlyKeys: {'rating', 'ratingCount', 'updatedAt'},
      fields: [
        _name,
        AdminField(key: 'cuisines', label: 'نوع الأكل'),
        AdminField(key: 'deliveryTime', label: 'مدة التوصيل'),
        AdminField(
          key: 'deliveryFee',
          label: 'سعر التوصيل',
          type: AdminFieldType.number,
        ),
        _published,
      ],
    ),
    AdminCollection(
      id: 'menu-categories',
      label: 'أقسام المنيو',
      readOnlyKeys: {'updatedAt'},
      fields: [
        AdminField(
          key: 'restaurantId',
          label: 'المطعم',
          type: AdminFieldType.reference,
          required: true,
          refCollection: 'restaurants',
        ),
        _name,
        _position,
      ],
    ),
    AdminCollection(
      id: 'menu-items',
      label: 'أطباق المنيو',
      subtitleKey: 'description',
      readOnlyKeys: {'rating', 'ratingCount', 'updatedAt'},
      fields: [
        AdminField(
          key: 'restaurantId',
          label: 'المطعم',
          type: AdminFieldType.reference,
          required: true,
          refCollection: 'restaurants',
        ),
        AdminField(
          key: 'categoryId',
          label: 'قسم المنيو',
          type: AdminFieldType.reference,
          required: true,
          refCollection: 'menu-categories',
        ),
        _name,
        _description,
        AdminField(
          key: 'price',
          label: 'السعر',
          type: AdminFieldType.number,
          required: true,
        ),
        AdminField(key: 'badge', label: 'شارة'),
        AdminField(
          key: 'calories',
          label: 'السعرات',
          type: AdminFieldType.number,
        ),
        _icon,
        _image,
        _published,
      ],
    ),
    AdminCollection(
      id: 'specialties',
      label: 'تخصصات الحجوزات',
      readOnlyKeys: {'updatedAt'},
      fields: [_name, _icon, _image, _position],
    ),
    AdminCollection(
      id: 'specialists',
      label: 'الأخصائيين',
      subtitleKey: 'title',
      readOnlyKeys: {
        'rating',
        'bookingsLabel',
        'commitmentPct',
        'reviews',
        'updatedAt',
      },
      fields: [
        _name,
        AdminField(key: 'title', label: 'المسمى'),
        AdminField(key: 'venueName', label: 'المكان'),
        AdminField(
          key: 'specialtyId',
          label: 'التخصص',
          type: AdminFieldType.reference,
          refCollection: 'specialties',
        ),
        AdminField(
          key: 'yearsExperience',
          label: 'سنين الخبرة',
          type: AdminFieldType.number,
        ),
        _image,
        _published,
      ],
    ),
    AdminCollection(
      id: 'venues',
      label: 'الأماكن',
      subtitleKey: 'tags',
      readOnlyKeys: {'distanceKm', 'priceFrom', 'nextSlotLabel', 'updatedAt'},
      fields: [
        _name,
        AdminField(key: 'tags', label: 'الوصف'),
        _icon,
        _image,
        _position,
      ],
    ),
  ];
}

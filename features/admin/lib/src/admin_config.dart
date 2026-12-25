import 'admin_strings.dart';
import 'domain/entities/admin_collection.dart';

/// Mount-time configuration (rule 9). Mirrors module.yaml.
final class AdminConfig {
  const AdminConfig({
    this.allowImageUrlEntry = true,
    List<AdminCollection>? collections,
    this.contentNotice,
  }) : _collections = collections;

  /// Lets the admin paste an image URL besides uploading a file.
  final bool allowImageUrlEntry;

  final List<AdminCollection>? _collections;

  /// What the dashboard manages. Collection ids and field keys match the
  /// backend admin API (`/admin/apps/{appId}/{collection}`).
  ///
  /// A host that passes its own list keeps it; otherwise the editor's own
  /// collections come back named in the app's language.
  List<AdminCollection> get collections =>
      _collections ?? defaultCollectionsFor(AdminStrings.forAppLanguage);

  /// A line shown above the lists, e.g. that content is still shared by
  /// every app. Null shows nothing.
  final String? contentNotice;

  /// The editor's collections in the app's own language, for a caller that
  /// holds no config (a test, a preview).
  static List<AdminCollection> get defaultCollections =>
      defaultCollectionsFor(AdminStrings.forAppLanguage);

  /// The editor's collections, named in [s]'s language.
  static List<AdminCollection> defaultCollectionsFor(AdminStrings s) {
    final name = AdminField(key: 'name', label: s.name, required: true);
    final icon = AdminField(
      key: 'iconKey',
      label: s.icon,
      type: AdminFieldType.icon,
    );
    final image = AdminField(
      key: 'imageUrl',
      label: s.image,
      type: AdminFieldType.image,
    );
    final published = AdminField(
      key: 'published',
      label: s.published,
      type: AdminFieldType.toggle,
    );
    final position = AdminField(
      key: 'position',
      label: s.position,
      type: AdminFieldType.number,
    );
    final description = AdminField(
      key: 'description',
      label: s.description,
      type: AdminFieldType.multiline,
    );
    return [
      AdminCollection(
        id: 'store-categories',
        label: s.storeCategories,
        subtitleKey: 'subtitle',
        readOnlyKeys: {'productCount', 'updatedAt'},
        fields: [
          name,
          AdminField(key: 'subtitle', label: s.shortDescription),
          icon,
          image,
          position,
          published,
        ],
      ),
      AdminCollection(
        id: 'products',
        label: s.products,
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
            label: s.category,
            type: AdminFieldType.reference,
            required: true,
            refCollection: 'store-categories',
          ),
          name,
          AdminField(key: 'brand', label: s.brand),
          description,
          AdminField(
            key: 'price',
            label: s.price,
            type: AdminFieldType.number,
            required: true,
          ),
          AdminField(
            key: 'oldPrice',
            label: s.oldPrice,
            type: AdminFieldType.number,
          ),
          AdminField(key: 'isNew', label: s.isNew, type: AdminFieldType.toggle),
          image,
          published,
        ],
      ),
      AdminCollection(
        id: 'restaurants',
        label: s.restaurants,
        subtitleKey: 'cuisines',
        readOnlyKeys: {'rating', 'ratingCount', 'updatedAt'},
        fields: [
          name,
          AdminField(key: 'cuisines', label: s.cuisines),
          AdminField(key: 'deliveryTime', label: s.deliveryTime),
          AdminField(
            key: 'deliveryFee',
            label: s.deliveryFee,
            type: AdminFieldType.number,
          ),
          published,
        ],
      ),
      AdminCollection(
        id: 'menu-categories',
        label: s.menuCategories,
        readOnlyKeys: {'updatedAt'},
        fields: [
          AdminField(
            key: 'restaurantId',
            label: s.restaurant,
            type: AdminFieldType.reference,
            required: true,
            refCollection: 'restaurants',
          ),
          name,
          position,
        ],
      ),
      AdminCollection(
        id: 'menu-items',
        label: s.menuItems,
        subtitleKey: 'description',
        readOnlyKeys: {'rating', 'ratingCount', 'updatedAt'},
        fields: [
          AdminField(
            key: 'restaurantId',
            label: s.restaurant,
            type: AdminFieldType.reference,
            required: true,
            refCollection: 'restaurants',
          ),
          AdminField(
            key: 'categoryId',
            label: s.menuCategory,
            type: AdminFieldType.reference,
            required: true,
            refCollection: 'menu-categories',
          ),
          name,
          description,
          AdminField(
            key: 'price',
            label: s.price,
            type: AdminFieldType.number,
            required: true,
          ),
          AdminField(key: 'badge', label: s.badge),
          AdminField(
            key: 'calories',
            label: s.calories,
            type: AdminFieldType.number,
          ),
          icon,
          image,
          published,
        ],
      ),
      AdminCollection(
        id: 'specialties',
        label: s.specialties,
        readOnlyKeys: {'updatedAt'},
        fields: [name, icon, image, position],
      ),
      AdminCollection(
        id: 'specialists',
        label: s.specialists,
        subtitleKey: 'title',
        readOnlyKeys: {
          'rating',
          'bookingsLabel',
          'commitmentPct',
          'reviews',
          'updatedAt',
        },
        fields: [
          name,
          AdminField(key: 'title', label: s.title),
          AdminField(key: 'venueName', label: s.place),
          AdminField(
            key: 'specialtyId',
            label: s.specialty,
            type: AdminFieldType.reference,
            refCollection: 'specialties',
          ),
          AdminField(
            key: 'yearsExperience',
            label: s.yearsExperience,
            type: AdminFieldType.number,
          ),
          image,
          published,
        ],
      ),
      AdminCollection(
        id: 'venues',
        label: s.venues,
        subtitleKey: 'tags',
        readOnlyKeys: {'distanceKm', 'priceFrom', 'nextSlotLabel', 'updatedAt'},
        fields: [
          name,
          AdminField(key: 'tags', label: s.tags),
          icon,
          image,
          position,
        ],
      ),
    ];
  }
}


import 'package:cloud_firestore/cloud_firestore.dart';

/// Cloudinary image URLs

const String roImage =
    'https://res.cloudinary.com/jenno1s3/image/upload/v1797496330/ro-water-purifier.png';

const String uvImage =
    'https://res.cloudinary.com/jenno1s3/image/upload/v1797496412/uv-water-purifier.png';

const String ufImage =
    'https://res.cloudinary.com/jenno1s3/image/upload/v1797496501/uf-water-purifier.png';

const String underSinkImage =
    'https://res.cloudinary.com/jenno1s3/image/upload/v1797496555/under-sink-purifier.png';

const String dispenserImage =
    'https://res.cloudinary.com/jenno1s3/image/upload/v1797499216/water-dispenser.jpg';

const String pumpImage =
    'https://res.cloudinary.com/jenno1s3/image/upload/v1797500425/water-pump.png';

const String filterImage =
    'https://res.cloudinary.com/jenno1s3/image/upload/v1797501238/filter-cartridge.png';

const String filterSetImage =
    'https://res.cloudinary.com/jenno1s3/image/upload/v1797515813/filters-cartridge-set.png';

const String accessoriesImage =
    'https://res.cloudinary.com/jenno1s3/image/upload/v1797515890/accessories.png';

const String uvLampImage =
    'https://res.cloudinary.com/jenno1s3/image/upload/v1797515938/uv-lamp.png';


/// Assign images to products based on slug.

String imageFor(String slug) {

  // Under-sink purifier
  if (slug == 'hydrapro-under-sink-ro') {
    return underSinkImage;
  }

  // UF purifiers
  if (slug == 'clearsip-uv-uf-6l' ||
      slug == 'clearsip-gravity-uf-18l') {
    return ufImage;
  }

  // RO purifiers
  if ([
    'aquapure-ro-uv-7l',
    'aquapure-ro-uv-tds-8l',
    'pureflow-ro-9l',
    'hydrapro-ro-mineral-10l',
    'purestream-copper-ro-8l',
    'commercial-ro-plant-25lph',
    'commercial-ro-plant-50lph',
  ].contains(slug)) {
    return roImage;
  }

  // Water dispensers and coolers
  if (slug.contains('dispenser') ||
      slug.contains('water-cooler')) {
    return dispenserImage;
  }

  // Water pumps
  if ([
    'ro-booster-pump-75gpd',
    'ro-booster-pump-100gpd',
    'ro-booster-pump-150gpd',
    'self-priming-pump-0-5hp',
    'centrifugal-pump-1hp',
    'commercial-dosing-pump',
  ].contains(slug)) {
    return pumpImage;
  }

  // UV lamp
  if (slug == 'uv-lamp-11w') {
    return uvLampImage;
  }

  // Filter cartridge set
  if ([
    'ro-service-filter-kit',
    'ro-membrane-75gpd',
    'ro-membrane-100gpd',
    'ro-membrane-150gpd',
    'uf-hollow-fibre-membrane',
    'mineral-cartridge',
    'alkaline-ph-cartridge',
  ].contains(slug)) {
    return filterSetImage;
  }

  // Individual filter cartridges
  if ([
    'sediment-filter-10in',
    'carbon-block-filter-10in',
    'gac-filter-10in',
    'spun-filter-5-micron',
    'big-blue-housing-20in',
  ].contains(slug)) {
    return filterImage;
  }

  // All remaining accessories and spare parts
  return accessoriesImage;
}


/// Product data
/// [slug, name, category, price, description]

const List<List<dynamic>> _products = [

  // Water Purifiers

  ['aquapure-ro-uv-7l', 'AquaPure RO+UV Water Purifier 7L', 'Water Purifiers', 12499, 'Wall-mounted RO+UV purifier with 7L tank for homes with borewell or tap water.'],

  ['aquapure-ro-uv-tds-8l', 'AquaPure RO+UV+TDS Controller 8L', 'Water Purifiers', 14999, 'RO+UV purifier with TDS controller to keep natural minerals in the water.'],

  ['pureflow-ro-9l', 'PureFlow RO Water Purifier 9L', 'Water Purifiers', 15999, 'Large 9L tank RO purifier for families of 5 or more.'],

  ['clearsip-uv-uf-6l', 'ClearSip UV+UF Water Purifier 6L', 'Water Purifiers', 8499, 'Non-electric-wastage UV+UF purifier for low-TDS municipal water.'],

  ['clearsip-gravity-uf-18l', 'ClearSip Gravity UF Purifier 18L', 'Water Purifiers', 2999, 'No electricity needed. Gravity based UF purifier with 18L storage.'],

  ['hydrapro-ro-mineral-10l', 'HydraPro RO+Mineralizer 10L', 'Water Purifiers', 17499, 'RO purifier that adds essential minerals back for better taste.'],

  ['hydrapro-under-sink-ro', 'HydraPro Under-Sink RO System', 'Water Purifiers', 13999, 'Compact under-sink RO that saves counter space in modern kitchens.'],

  ['purestream-copper-ro-8l', 'PureStream Copper RO+UV 8L', 'Water Purifiers', 16999, 'RO+UV purifier with copper infusion tank.'],

  ['commercial-ro-plant-25lph', 'Commercial RO Plant 25 LPH', 'Water Purifiers', 38999, 'Commercial RO plant for shops, clinics and small offices.'],

  ['commercial-ro-plant-50lph', 'Commercial RO Plant 50 LPH', 'Water Purifiers', 62999, 'Higher capacity commercial RO plant for schools and hotels.'],


  // Dispensers

  ['hot-cold-dispenser-floor', 'Hot & Cold Water Dispenser (Floor Standing)', 'Dispensers', 11499, 'Floor standing dispenser with hot and cold taps and cabinet.'],

  ['hot-normal-cold-dispenser', 'Hot, Normal & Cold Water Dispenser', 'Dispensers', 13499, 'Three-temperature dispenser with child safety lock on hot tap.'],

  ['table-top-dispenser', 'Table Top Hot & Cold Dispenser', 'Dispensers', 6999, 'Compact table top dispenser for small kitchens and offices.'],

  ['bottom-load-dispenser', 'Bottom Loading Water Dispenser', 'Dispensers', 14999, 'Bottom-loading design so you never lift a heavy can.'],

  ['bottle-top-dispenser', 'Bottle-Top Water Dispenser', 'Dispensers', 5499, 'Fits on top of a standard 20L can with hot and cold taps.'],

  ['commercial-water-cooler-40l', 'Commercial Water Cooler 40L', 'Dispensers', 28999, 'Stainless steel water cooler for schools, factories and offices.'],


  // Pumps

  ['ro-booster-pump-75gpd', 'RO Booster Pump 75 GPD', 'Pumps', 1299, 'Diaphragm booster pump for 75 GPD RO membranes.'],

  ['ro-booster-pump-100gpd', 'RO Booster Pump 100 GPD', 'Pumps', 1599, 'Diaphragm booster pump for 100 GPD RO membranes.'],

  ['ro-booster-pump-150gpd', 'RO Booster Pump 150 GPD', 'Pumps', 1899, 'High flow booster pump for 150 GPD RO membranes.'],

  ['self-priming-pump-0-5hp', 'Self-Priming Water Pump 0.5 HP', 'Pumps', 4299, 'Self-priming pump for lifting water to overhead tanks.'],

  ['centrifugal-pump-1hp', 'Centrifugal Water Pump 1 HP', 'Pumps', 6499, 'Heavy duty centrifugal pump for homes and small farms.'],

  ['commercial-dosing-pump', 'Commercial Dosing Pump', 'Pumps', 3499, 'Adjustable dosing pump for commercial RO and chemical dosing.'],


  // Filters & Cartridges

  ['sediment-filter-10in', 'Sediment Filter Cartridge 10 inch', 'Filters', 149, 'Removes sand, dust and rust particles from incoming water.'],

  ['carbon-block-filter-10in', 'Carbon Block Filter 10 inch', 'Filters', 249, 'Reduces chlorine, bad taste and odour.'],

  ['gac-filter-10in', 'GAC Filter 10 inch', 'Filters', 229, 'Granular activated carbon filter for better taste and smell.'],

  ['spun-filter-5-micron', 'Spun Filter 5 Micron', 'Filters', 99, 'Low cost pre-filter that catches fine suspended particles.'],

  ['ro-membrane-75gpd', 'RO Membrane 75 GPD', 'Filters', 899, 'Replacement RO membrane for 75 GPD RO purifiers.'],

  ['ro-membrane-100gpd', 'RO Membrane 100 GPD', 'Filters', 1099, 'Higher output replacement RO membrane.'],

  ['ro-membrane-150gpd', 'RO Membrane 150 GPD', 'Filters', 1399, 'High output membrane for large families and light commercial use.'],

  ['uf-hollow-fibre-membrane', 'UF Hollow Fibre Membrane', 'Filters', 699, 'Ultrafiltration membrane that removes bacteria and cysts.'],

  ['mineral-cartridge', 'Mineral Cartridge', 'Filters', 349, 'Adds calcium and magnesium after RO purification.'],

  ['alkaline-ph-cartridge', 'Alkaline pH Booster Cartridge', 'Filters', 399, 'Raises the pH of purified water.'],

  ['big-blue-housing-20in', 'Big Blue Filter Housing 20 inch', 'Filters', 1299, 'Heavy duty housing for whole house sediment filtration.'],

  ['ro-service-filter-kit', 'Complete RO Service Filter Kit', 'Filters', 1799, 'Sediment, carbon and spun filters bundled for annual service.'],


  // Spare Parts

  ['uv-lamp-11w', 'UV Lamp 11W', 'Spare Parts', 449, 'Replacement UV lamp that kills bacteria and viruses.'],

  ['uv-choke-adapter', 'UV Choke Adapter', 'Spare Parts', 299, 'Choke that drives the UV lamp in RO+UV purifiers.'],

  ['smps-adapter-24v', 'SMPS Adapter 24V 1.5A', 'Spare Parts', 399, 'Power supply adapter for RO purifiers.'],

  ['solenoid-valve-24v', 'Solenoid Valve 24V', 'Spare Parts', 349, 'Controls inlet water flow in RO purifiers.'],

  ['ro-membrane-housing', 'RO Membrane Housing', 'Spare Parts', 549, 'Housing that holds the RO membrane.'],

  ['float-valve', 'Float Valve', 'Spare Parts', 179, 'Stops water flow when the storage tank is full.'],

  ['flow-restrictor-300ml', 'Flow Restrictor 300ml', 'Spare Parts', 129, 'Controls the reject water flow of the RO membrane.'],

  ['check-valve', 'Check Valve', 'Spare Parts', 99, 'One-way valve that protects the RO membrane.'],

  ['high-pressure-switch', 'High Pressure Switch', 'Spare Parts', 249, 'Switches off the pump when the tank is full.'],

  ['low-pressure-switch', 'Low Pressure Switch', 'Spare Parts', 229, 'Protects the pump when inlet pressure is low.'],

  ['ro-storage-tank-12l', 'RO Storage Tank 12L', 'Spare Parts', 749, 'Replacement food grade pressurized storage tank.'],

  ['ro-faucet-tap', 'RO Faucet Tap', 'Spare Parts', 199, 'Replacement tap for purifier or dispenser.'],

  ['tubing-quarter-inch-10m', 'Tubing 1/4 inch (10 m)', 'Spare Parts', 249, 'Food grade tubing for RO connections.'],

  ['quick-connector-set', 'Quick Connector Set', 'Spare Parts', 199, 'Set of push-fit connectors for RO plumbing.'],

  ['digital-tds-meter', 'Digital TDS Meter', 'Spare Parts', 399, 'Check the TDS level of your water in seconds.'],


  // Accessories

  ['water-can-20l', '20L Water Can', 'Accessories', 349, 'Food grade 20 litre can for dispensers.'],

  ['can-hand-pump', 'Hand Pump for 20L Can', 'Accessories', 399, 'Manual hand pump for dispensing from a water can.'],

  ['installation-kit', 'Purifier Installation Kit', 'Accessories', 599, 'Pipes, clamps and fittings for installing a wall mounted purifier.'],

  ['wall-mount-bracket', 'Wall Mount Bracket', 'Accessories', 299, 'Strong bracket for mounting a purifier on the wall.'],

  ['teflon-tape-pack', 'Teflon Tape (Pack of 10)', 'Accessories', 99, 'Leak-proof thread seal tape for plumbing joints.'],

  ['membrane-cleaning-chemical', 'RO Membrane Cleaning Chemical 500ml', 'Accessories', 499, 'Cleans scale and fouling from RO membranes.'],
];


/// Original seeder.
/// This writes product details and resets stock to 50.
/// Do not run this just to update images.

Future<int> seedProducts() async {
  final db = FirebaseFirestore.instance;
  final batch = db.batch();

  for (final p in _products) {
    final slug = p[0] as String;
    final price = p[3] as int;

    batch.set(
      db.collection('products').doc(slug),
      {
        'name': p[1],
        'category': p[2],
        'price': price,
        'wholesalePrice': (price * 0.75).round(),
        'description': p[4],
        'imageUrl': imageFor(slug),
        'stock': 50,
      },
      SetOptions(merge: true),
    );
  }

  await batch.commit();

  return _products.length;
}


/// Update ONLY imageUrl in Firestore.
/// Existing prices, stock and other fields stay unchanged.

Future<int> updateProductImages() async {
  final db = FirebaseFirestore.instance;
  final batch = db.batch();

  for (final p in _products) {
    final slug = p[0] as String;

    batch.update(
      db.collection('products').doc(slug),
      {
        'imageUrl': imageFor(slug),
      },
    );
  }

  await batch.commit();

  print('All product images updated successfully!');

  return _products.length;
}

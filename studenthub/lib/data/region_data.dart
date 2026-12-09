class CountryRegion {
  const CountryRegion({
    required this.name,
    required this.dialCode,
    required this.phoneHint,
    required this.minPhoneLength,
    required this.maxPhoneLength,
    required this.allowedPrefixes,
    required this.districts,
    required this.cities,
    this.districtAliases = const {},
    this.cityAliases = const {},
  });

  final String name;
  final String dialCode;
  final String phoneHint;
  final int minPhoneLength;
  final int maxPhoneLength;
  final List<String> allowedPrefixes;
  final List<String> districts;
  final List<String> cities;
  final Map<String, String> districtAliases;
  final Map<String, String> cityAliases;

  String? validatePhone(String rawInput) {
    final digits = rawInput.replaceAll(RegExp(r'[\s\-()]'), '');
    if (digits.isEmpty) {
      return 'Please enter phone number.';
    }
    if (!RegExp(r'^\d+$').hasMatch(digits)) {
      return 'Phone number must contain digits only.';
    }
    if (digits.length < minPhoneLength || digits.length > maxPhoneLength) {
      if (minPhoneLength == maxPhoneLength) {
        return 'Phone number for $name must be $minPhoneLength digits.';
      }
      return 'Phone number for $name must be $minPhoneLength-$maxPhoneLength digits.';
    }
    if (allowedPrefixes.isNotEmpty &&
        !allowedPrefixes.any((prefix) => digits.startsWith(prefix))) {
      return 'For $name, phone number must start with ${allowedPrefixes.join(', ')}.';
    }
    return null;
  }

  String? normalizeDistrict(String input) {
    final trimmed = input.trim().toLowerCase();
    if (trimmed.isEmpty) return null;
    for (final district in districts) {
      if (district.toLowerCase() == trimmed) {
        return district;
      }
    }
    return districtAliases[trimmed];
  }

  String? normalizeCity(String input) {
    final trimmed = input.trim().toLowerCase();
    if (trimmed.isEmpty) return null;
    for (final city in cities) {
      if (city.toLowerCase() == trimmed) {
        return city;
      }
    }
    return cityAliases[trimmed];
  }
}

const List<String> _bangladeshDistricts = [
  'Bagerhat',
  'Bandarban',
  'Barguna',
  'Barishal',
  'Bhola',
  'Bogura',
  'Brahmanbaria',
  'Chandpur',
  'Chapainawabganj',
  'Chattogram',
  'Chuadanga',
  'Cox\'s Bazar',
  'Cumilla',
  'Dhaka',
  'Dinajpur',
  'Faridpur',
  'Feni',
  'Gaibandha',
  'Gazipur',
  'Gopalganj',
  'Habiganj',
  'Jamalpur',
  'Jashore',
  'Jhalokati',
  'Jhenaidah',
  'Joypurhat',
  'Khagrachhari',
  'Khulna',
  'Kishoreganj',
  'Kurigram',
  'Kushtia',
  'Lakshmipur',
  'Lalmonirhat',
  'Madaripur',
  'Magura',
  'Manikganj',
  'Meherpur',
  'Moulvibazar',
  'Munshiganj',
  'Mymensingh',
  'Naogaon',
  'Narail',
  'Narayanganj',
  'Narsingdi',
  'Natore',
  'Netrokona',
  'Nilphamari',
  'Noakhali',
  'Pabna',
  'Panchagarh',
  'Patuakhali',
  'Pirojpur',
  'Rajbari',
  'Rajshahi',
  'Rangamati',
  'Rangpur',
  'Satkhira',
  'Shariatpur',
  'Sherpur',
  'Sirajganj',
  'Sunamganj',
  'Sylhet',
  'Tangail',
  'Thakurgaon',
];

const Map<String, String> _bangladeshAliases = {
  'chittagong': 'Chattogram',
  'comilla': 'Cumilla',
  'barisal': 'Barishal',
  'bogra': 'Bogura',
  'jessore': 'Jashore',
  'coxs bazar': 'Cox\'s Bazar',
  'coxsbazar': 'Cox\'s Bazar',
};

const List<String> _bangladeshCities = [
  ..._bangladeshDistricts,
  'Savar',
  'Tongi',
  'Uttara',
  'Mirpur',
  'Ashulia',
  'Keraniganj',
  'Saidpur',
  'Bhairab',
  'Chakaria',
  'Sreemangal',
];

const List<CountryRegion> kSupportedCountries = [
  CountryRegion(
    name: 'Bangladesh',
    dialCode: '+88',
    phoneHint: '01712345678',
    minPhoneLength: 11,
    maxPhoneLength: 11,
    allowedPrefixes: ['017', '013', '019', '016', '012'],
    districts: _bangladeshDistricts,
    cities: _bangladeshCities,
    districtAliases: _bangladeshAliases,
    cityAliases: _bangladeshAliases,
  ),
  CountryRegion(
    name: 'India',
    dialCode: '+91',
    phoneHint: '9876543210',
    minPhoneLength: 10,
    maxPhoneLength: 10,
    allowedPrefixes: ['6', '7', '8', '9'],
    districts: [
      'Ahmedabad',
      'Bengaluru',
      'Bhopal',
      'Chennai',
      'Delhi',
      'Hyderabad',
      'Jaipur',
      'Kolkata',
      'Lucknow',
      'Mumbai',
      'Nagpur',
      'Patna',
      'Pune',
      'Surat',
    ],
    cities: [
      'Ahmedabad',
      'Bengaluru',
      'Bhopal',
      'Chandigarh',
      'Chennai',
      'Delhi',
      'Gurugram',
      'Hyderabad',
      'Jaipur',
      'Kolkata',
      'Lucknow',
      'Mumbai',
      'New Delhi',
      'Noida',
      'Pune',
      'Surat',
    ],
    districtAliases: {'bangalore': 'Bengaluru', 'calcutta': 'Kolkata'},
    cityAliases: {'bangalore': 'Bengaluru', 'calcutta': 'Kolkata'},
  ),
  CountryRegion(
    name: 'Pakistan',
    dialCode: '+92',
    phoneHint: '03001234567',
    minPhoneLength: 10,
    maxPhoneLength: 11,
    allowedPrefixes: ['03', '3'],
    districts: [
      'Faisalabad',
      'Gujranwala',
      'Hyderabad',
      'Islamabad',
      'Karachi',
      'Lahore',
      'Multan',
      'Peshawar',
      'Quetta',
      'Rawalpindi',
      'Sialkot',
    ],
    cities: [
      'Faisalabad',
      'Gujranwala',
      'Hyderabad',
      'Islamabad',
      'Karachi',
      'Lahore',
      'Multan',
      'Peshawar',
      'Quetta',
      'Rawalpindi',
      'Sialkot',
    ],
  ),
  CountryRegion(
    name: 'United States',
    dialCode: '+1',
    phoneHint: '4155550199',
    minPhoneLength: 10,
    maxPhoneLength: 10,
    allowedPrefixes: [],
    districts: [
      'California',
      'Florida',
      'Georgia',
      'Illinois',
      'Massachusetts',
      'New Jersey',
      'New York',
      'Texas',
      'Virginia',
      'Washington',
    ],
    cities: [
      'Atlanta',
      'Austin',
      'Boston',
      'Chicago',
      'Dallas',
      'Houston',
      'Los Angeles',
      'Miami',
      'New York',
      'San Francisco',
      'Seattle',
    ],
  ),
  CountryRegion(
    name: 'United Kingdom',
    dialCode: '+44',
    phoneHint: '07700900123',
    minPhoneLength: 10,
    maxPhoneLength: 11,
    allowedPrefixes: ['07', '7'],
    districts: [
      'Birmingham',
      'Bristol',
      'Cambridge',
      'Cardiff',
      'Edinburgh',
      'Glasgow',
      'Leeds',
      'Liverpool',
      'London',
      'Manchester',
      'Oxford',
      'Sheffield',
    ],
    cities: [
      'Birmingham',
      'Bristol',
      'Cambridge',
      'Cardiff',
      'Edinburgh',
      'Glasgow',
      'Leeds',
      'Liverpool',
      'London',
      'Manchester',
      'Oxford',
      'Sheffield',
    ],
  ),
  CountryRegion(
    name: 'Canada',
    dialCode: '+1',
    phoneHint: '4165550199',
    minPhoneLength: 10,
    maxPhoneLength: 10,
    allowedPrefixes: [],
    districts: [
      'Alberta',
      'British Columbia',
      'Manitoba',
      'Nova Scotia',
      'Ontario',
      'Quebec',
      'Saskatchewan',
    ],
    cities: [
      'Calgary',
      'Edmonton',
      'Halifax',
      'Montreal',
      'Ottawa',
      'Toronto',
      'Vancouver',
      'Winnipeg',
    ],
  ),
  CountryRegion(
    name: 'Australia',
    dialCode: '+61',
    phoneHint: '0412345678',
    minPhoneLength: 9,
    maxPhoneLength: 10,
    allowedPrefixes: ['04', '4'],
    districts: [
      'New South Wales',
      'Queensland',
      'South Australia',
      'Tasmania',
      'Victoria',
      'Western Australia',
    ],
    cities: [
      'Adelaide',
      'Brisbane',
      'Canberra',
      'Hobart',
      'Melbourne',
      'Perth',
      'Sydney',
    ],
  ),
  CountryRegion(
    name: 'Malaysia',
    dialCode: '+60',
    phoneHint: '0123456789',
    minPhoneLength: 9,
    maxPhoneLength: 11,
    allowedPrefixes: ['01', '1'],
    districts: [
      'Johor',
      'Kedah',
      'Kelantan',
      'Kuala Lumpur',
      'Melaka',
      'Pahang',
      'Penang',
      'Perak',
      'Sabah',
      'Sarawak',
      'Selangor',
    ],
    cities: [
      'George Town',
      'Ipoh',
      'Johor Bahru',
      'Kota Kinabalu',
      'Kuala Lumpur',
      'Kuching',
      'Melaka',
      'Petaling Jaya',
      'Shah Alam',
      'Subang Jaya',
    ],
  ),
  CountryRegion(
    name: 'United Arab Emirates',
    dialCode: '+971',
    phoneHint: '501234567',
    minPhoneLength: 9,
    maxPhoneLength: 10,
    allowedPrefixes: ['05', '5'],
    districts: [
      'Abu Dhabi',
      'Ajman',
      'Dubai',
      'Fujairah',
      'Ras Al Khaimah',
      'Sharjah',
      'Umm Al Quwain',
    ],
    cities: [
      'Abu Dhabi',
      'Ajman',
      'Al Ain',
      'Dubai',
      'Fujairah',
      'Ras Al Khaimah',
      'Sharjah',
    ],
  ),
  CountryRegion(
    name: 'Saudi Arabia',
    dialCode: '+966',
    phoneHint: '0501234567',
    minPhoneLength: 9,
    maxPhoneLength: 10,
    allowedPrefixes: ['05', '5'],
    districts: [
      'Al Madinah',
      'Asir',
      'Eastern Province',
      'Makkah',
      'Qassim',
      'Riyadh',
      'Tabuk',
    ],
    cities: [
      'Dammam',
      'Jeddah',
      'Khobar',
      'Madinah',
      'Makkah',
      'Riyadh',
      'Taif',
    ],
  ),
];

CountryRegion findCountryByName(String? name) {
  if (name != null) {
    for (final country in kSupportedCountries) {
      if (country.name.toLowerCase() == name.toLowerCase()) {
        return country;
      }
    }
  }
  return kSupportedCountries.first;
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

class Page3 extends StatefulWidget {
  const Page3({super.key});

  @override
  State<Page3> createState() => _Page3State();
}

class _Page3State extends State<Page3> {
  List<dynamic> countries = [];
  List<dynamic> filteredCountries = [];
  bool isLoading = true;
  bool hasError = false;
  String errorMessage = '';
  final TextEditingController _searchController = TextEditingController();

  // Multiple API endpoints as fallbacks
  final List<String> apiEndpoints = [
    'https://countriesnow.space/api/v0.1/countries/info?returns=currency,flag,unicodeFlag,dialCode,name,capital,region,subregion',
  ];

  int currentApiIndex = 0;

  @override
  void initState() {
    super.initState();
    fetchCountries();
  }

  Future<void> fetchCountries() async {
    if (currentApiIndex >= apiEndpoints.length) {
      setState(() {
        isLoading = false;
        hasError = true;
        errorMessage =
            'All API endpoints failed. Please check your internet connection.';
      });
      return;
    }

    try {
      final response = await http
          .get(Uri.parse(apiEndpoints[currentApiIndex]))
          .timeout(const Duration(seconds: 15));

      if (response.statusCode == 200) {
        final dynamic data = json.decode(response.body);

        List<dynamic> countriesList = [];

        // Handle different API response formats
        if (apiEndpoints[currentApiIndex].contains('countriesnow.space')) {
          // CountriesNow API format
          final responseData = data as Map<String, dynamic>;
          if (responseData['data'] != null) {
            countriesList = responseData['data'] as List<dynamic>;
          }
        } else {
          // REST Countries API format
          countriesList = data as List<dynamic>;
        }

        if (countriesList.isEmpty) {
          throw Exception('No countries data received');
        }

        setState(() {
          countries = countriesList;
          // Sort only if we have name data
          if (countries.isNotEmpty &&
              _getCountryName(countries.first) != null) {
            countries.sort(
              (a, b) => _getCountryName(a)!.compareTo(_getCountryName(b)!),
            );
          }
          filteredCountries = countries;
          isLoading = false;
          hasError = false;
        });
      } else {
        // Try next API endpoint
        currentApiIndex++;
        if (currentApiIndex < apiEndpoints.length) {
          fetchCountries(); // Retry with next endpoint
        } else {
          setState(() {
            isLoading = false;
            hasError = true;
            errorMessage =
                'API Error: ${response.statusCode}. Failed to load countries.';
          });
        }
      }
    } catch (e) {
      // Try next API endpoint
      currentApiIndex++;
      if (currentApiIndex < apiEndpoints.length) {
        fetchCountries(); // Retry with next endpoint
      } else {
        setState(() {
          isLoading = false;
          hasError = true;
          errorMessage = 'Network Error: $e';
        });
      }
    }
  }

  // Helper method to get country name from different API formats
  String? _getCountryName(dynamic country) {
    if (country is Map<String, dynamic>) {
      if (country['name'] is Map) {
        // REST Countries v3 format
        final name = country['name'] as Map<String, dynamic>;
        return name['common']?.toString() ?? name['official']?.toString();
      } else if (country['name'] is String) {
        // REST Countries v2 format or CountriesNow format
        return country['name'] as String;
      }
    }
    return null;
  }

  void _searchCountry(String query) {
    if (query.isEmpty) {
      setState(() {
        filteredCountries = countries;
      });
      return;
    }

    final results = countries.where((country) {
      final name = _getCountryName(country)?.toLowerCase() ?? '';
      final capital = _getCapital(country)?.toLowerCase() ?? '';
      final region = _getRegion(country)?.toLowerCase() ?? '';

      return name.contains(query.toLowerCase()) ||
          capital.contains(query.toLowerCase()) ||
          region.contains(query.toLowerCase());
    }).toList();

    setState(() {
      filteredCountries = results;
    });
  }

  String? _getCapital(dynamic country) {
    if (country is Map<String, dynamic>) {
      if (country['capital'] is List) {
        final capital = country['capital'] as List<dynamic>;
        return capital.isNotEmpty ? capital[0].toString() : null;
      } else if (country['capital'] is String) {
        return country['capital'] as String;
      }
    }
    return null;
  }

  String? _getRegion(dynamic country) {
    if (country is Map<String, dynamic>) {
      return country['region']?.toString();
    }
    return null;
  }

  void _clearSearch() {
    _searchController.clear();
    _searchCountry('');
  }

  void _openCountryDetail(dynamic country) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => CountryDetailSheet(country: country),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('World Countries 🌍'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
        actions: [
          if (hasError)
            IconButton(
              onPressed: () {
                setState(() {
                  currentApiIndex = 0;
                  isLoading = true;
                  hasError = false;
                });
                fetchCountries();
              },
              icon: const Icon(Icons.refresh),
              tooltip: 'Retry',
            ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(),
                  SizedBox(height: 16),
                  Text('Loading countries...'),
                ],
              ),
            )
          : hasError
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 64, color: Colors.red),
                  const SizedBox(height: 16),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32.0),
                    child: Text(
                      errorMessage,
                      textAlign: TextAlign.center,
                      style: const TextStyle(fontSize: 16),
                    ),
                  ),
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: () {
                      setState(() {
                        currentApiIndex = 0;
                        isLoading = true;
                        hasError = false;
                      });
                      fetchCountries();
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            )
          : Column(
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      hintText: 'Search by name, capital, or region...',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _searchController.text.isNotEmpty
                          ? IconButton(
                              onPressed: _clearSearch,
                              icon: const Icon(Icons.clear),
                            )
                          : null,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 12,
                      ),
                    ),
                    onChanged: _searchCountry,
                  ),
                ),
                // Results Count
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16.0),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        '${filteredCountries.length} countries found',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (filteredCountries.length != countries.length)
                        TextButton(
                          onPressed: _clearSearch,
                          child: const Text('Clear filter'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 8),
                // Countries List
                Expanded(
                  child: filteredCountries.isEmpty
                      ? const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.search_off,
                                size: 64,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 16),
                              Text(
                                'No countries found',
                                style: TextStyle(fontSize: 18),
                              ),
                              Text(
                                'Try a different search term',
                                style: TextStyle(color: Colors.grey),
                              ),
                            ],
                          ),
                        )
                      : ListView.builder(
                          itemCount: filteredCountries.length,
                          itemBuilder: (context, index) {
                            final country = filteredCountries[index];
                            return CountryCard(
                              country: country,
                              onTap: () => _openCountryDetail(country),
                            );
                          },
                        ),
                ),
              ],
            ),
      floatingActionButton: hasError || isLoading
          ? null
          : FloatingActionButton(
              onPressed: () {
                setState(() {
                  currentApiIndex = 0;
                  isLoading = true;
                });
                fetchCountries();
              },
              child: const Icon(Icons.refresh),
              tooltip: 'Refresh',
            ),
    );
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }
}

// Country Card Widget
class CountryCard extends StatelessWidget {
  final dynamic country;
  final VoidCallback onTap;

  const CountryCard({super.key, required this.country, required this.onTap});

  String? _getCountryName(dynamic country) {
    if (country is Map<String, dynamic>) {
      if (country['name'] is Map) {
        final name = country['name'] as Map<String, dynamic>;
        return name['common']?.toString() ?? name['official']?.toString();
      } else if (country['name'] is String) {
        return country['name'] as String;
      }
    }
    return 'Unknown';
  }

  String? _getCountryFlag(dynamic country) {
    if (country is Map<String, dynamic>) {
      if (country['flags'] is Map) {
        final flags = country['flags'] as Map<String, dynamic>;
        return flags['png'] ?? flags['svg'];
      } else if (country['flag'] is String) {
        return country['flag'] as String;
      }
    }
    return null;
  }

  String? _getCapital(dynamic country) {
    if (country is Map<String, dynamic>) {
      if (country['capital'] is List) {
        final capital = country['capital'] as List<dynamic>;
        return capital.isNotEmpty ? capital[0].toString() : 'N/A';
      } else if (country['capital'] is String) {
        return country['capital'] as String;
      }
    }
    return 'N/A';
  }

  String? _getRegion(dynamic country) {
    if (country is Map<String, dynamic>) {
      return country['region']?.toString() ?? 'N/A';
    }
    return 'N/A';
  }

  @override
  Widget build(BuildContext context) {
    final countryName = _getCountryName(country) ?? 'Unknown';
    final flagUrl = _getCountryFlag(country);
    final capital = _getCapital(country);
    final region = _getRegion(country);

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      elevation: 2,
      child: ListTile(
        leading: flagUrl != null
            ? Container(
                width: 60,
                height: 40,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6),
                  image: DecorationImage(
                    image: NetworkImage(flagUrl),
                    fit: BoxFit.cover,
                  ),
                ),
              )
            : const Icon(Icons.flag, size: 40, color: Colors.grey),
        title: Text(
          countryName,
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Capital: $capital'),
            const SizedBox(height: 2),
            Text(
              'Region: $region',
              style: TextStyle(color: Colors.grey[600], fontSize: 12),
            ),
          ],
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: onTap,
      ),
    );
  }
}

// Country Detail Bottom Sheet
class CountryDetailSheet extends StatelessWidget {
  final dynamic country;

  const CountryDetailSheet({super.key, required this.country});

  String? _getCountryName(dynamic country) {
    if (country is Map<String, dynamic>) {
      if (country['name'] is Map) {
        final name = country['name'] as Map<String, dynamic>;
        return name['common']?.toString() ?? name['official']?.toString();
      } else if (country['name'] is String) {
        return country['name'] as String;
      }
    }
    return 'Unknown';
  }

  String? _getOfficialName(dynamic country) {
    if (country is Map<String, dynamic>) {
      if (country['name'] is Map) {
        final name = country['name'] as Map<String, dynamic>;
        return name['official']?.toString();
      }
    }
    return _getCountryName(country);
  }

  String? _getCountryFlag(dynamic country) {
    if (country is Map<String, dynamic>) {
      if (country['flags'] is Map) {
        final flags = country['flags'] as Map<String, dynamic>;
        return flags['png'] ?? flags['svg'];
      } else if (country['flag'] is String) {
        return country['flag'] as String;
      }
    }
    return null;
  }

  String _getCapital(dynamic country) {
    if (country is Map<String, dynamic>) {
      if (country['capital'] is List) {
        final capital = country['capital'] as List<dynamic>;
        return capital.isNotEmpty ? capital[0].toString() : 'N/A';
      } else if (country['capital'] is String) {
        return country['capital'] as String;
      }
    }
    return 'N/A';
  }

  String _getDetail(String key, [String fallback = 'N/A']) {
    if (country is Map<String, dynamic>) {
      return country[key]?.toString() ?? fallback;
    }
    return fallback;
  }

  @override
  Widget build(BuildContext context) {
    final countryName = _getCountryName(country) ?? 'Unknown';
    final officialName = _getOfficialName(country) ?? countryName;
    final flagUrl = _getCountryFlag(country);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.9,
      maxChildSize: 0.95,
      minChildSize: 0.5,
      builder: (_, controller) => Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: [
            BoxShadow(blurRadius: 10, color: Colors.black.withOpacity(0.2)),
          ],
        ),
        child: Column(
          children: [
            // Header
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Colors.blue,
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
              ),
              child: Row(
                children: [
                  if (flagUrl != null)
                    Container(
                      width: 80,
                      height: 60,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                          image: NetworkImage(flagUrl),
                          fit: BoxFit.cover,
                        ),
                        boxShadow: [
                          BoxShadow(
                            blurRadius: 4,
                            color: Colors.black.withOpacity(0.3),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          countryName,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                        Text(
                          officialName,
                          style: const TextStyle(
                            fontSize: 14,
                            color: Colors.white70,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            // Content
            Expanded(
              child: ListView(
                controller: controller,
                padding: const EdgeInsets.all(16),
                children: [
                  _buildDetailRow('Capital', _getCapital(country)),
                  _buildDetailRow('Region', _getDetail('region')),
                  _buildDetailRow('Subregion', _getDetail('subregion')),
                  _buildDetailRow('Population', _getDetail('population')),
                  _buildDetailRow('Area', '${_getDetail('area')} km²'),
                  _buildDetailRow(
                    'Timezone',
                    _getDetail(
                      'timezones',
                      'N/A',
                    ).replaceAll('[', '').replaceAll(']', ''),
                  ),
                  if (_getDetail('languages') != 'N/A')
                    _buildDetailRow(
                      'Languages',
                      _getDetail(
                        'languages',
                      ).replaceAll('{', '').replaceAll('}', ''),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 120,
            child: Text(
              '$label:',
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                color: Colors.blue,
              ),
            ),
          ),
          const SizedBox(width: 8),
          Expanded(child: Text(value, style: const TextStyle(fontSize: 14))),
        ],
      ),
    );
  }
}

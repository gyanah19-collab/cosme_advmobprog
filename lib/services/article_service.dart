import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

import '../constants.dart';
import '../models/article_model.dart';

class ArticleService {
  ArticleService({
    http.Client? client,
  }) : _client = client ?? http.Client();

  final http.Client _client;

  static final Map<String, SourceMetadata> _metadataCache =
      <String, SourceMetadata>{};

  static const List<Article> _articles = [
    Article(
      id: 1,
      title:
          'Accountability washed away in Philippine flood control corruption',
      summary:
          'East Asia Forum analysis on alleged corruption and weak accountability in Philippine flood-control projects, with attention to procurement, campaign finance, oversight, and the consequences for disaster resilience.',
      source: 'East Asia Forum',
      url:
          'https://eastasiaforum.org/2025/12/02/accountability-washed-away-in-philippine-flood-control-corruption/',
      category: 'Governance',
      kind: ArticleKind.analysis,
      author: 'Cleo Anne Calimbahin',
      publishedDate: 'Dec 2, 2025',
      imagePath: 'assets/images/flood_control.jpg',
    ),

    Article(
      id: 2,
      title:
          'Reject #NakakaPAXshit SILICA in the Philippines!',
      summary:
          'A Change.org petition opposing the Pax Silica initiative in the Philippines. The petition raises concerns about land, water, energy, mineral extraction, employment, the environment, and national sovereignty.',
      source: 'Change.org',
      url:
          'https://www.change.org/p/reject-nakakapaxshit-silica-in-the-philippines',
      category: 'Technology & Society',
      kind: ArticleKind.petition,
      author: 'KASAMA BulSU',
      publishedDate: 'Jul 21, 2026',
      imagePath: 'assets/images/pax_silica_change.jpg',
    ),

    Article(
      id: 3,
      title:
          'REJECT Pax Silica and US-Israeli expansion in the Philippines!',
      summary:
          'An Action Network petition calling on the Philippine government to reject Pax Silica and what its organizers describe as expanded foreign strategic and corporate influence in the country.',
      source: 'Action Network',
      url:
          'https://actionnetwork.org/petitions/reject-pax-silica-and-us-israeli-expansion-in-the-philippines',
      category: 'Technology & Society',
      kind: ArticleKind.petition,
      author: 'Laban ng Masa',
      imagePath: 'assets/images/pax_silica_action.jpg',
    ),

    Article(
      id: 4,
      title:
          "Pulse Asia: 94% of Filipinos say corruption in PH gov't is widespread",
      summary:
          'INQUIRER.net report on a Pulse Asia survey in which 94% of Filipino adults said corruption in government was widespread.',
      source: 'INQUIRER.net',
      url:
          'https://newsinfo.inquirer.net/2165708/pulse-asia-94-of-filipinos-say-corruption-in-ph-govt-is-widespread',
      category: 'Governance',
      kind: ArticleKind.article,
      publishedDate: 'Jan 9, 2026',
      imagePath: 'assets/images/corruption_pulse_asia.jpg',
    ),

    Article(
      id: 5,
      title:
          'Palace: Flood control cases remain under investigation',
      summary:
          'Philippine News Agency report on Malacanang saying investigations and court proceedings involving alleged ghost and substandard government flood-control projects remain ongoing.',
      source: 'Philippine News Agency',
      url:
          'https://www.pna.gov.ph/articles/1279574',
      category: 'Governance',
      kind: ArticleKind.article,
      publishedDate: 'Jul 16, 2026',
      imagePath: 'assets/images/pna_article.jpg',
    ),

    Article(
      id: 6,
      title:
          "Flood-Control Fiasco: A Policy Reckoning for Accountability in the Philippines' Climate Risk Governance",
      summary:
          'UP CIDS policy analysis linking flood-control irregularities with climate-risk governance and calling for transparent budgeting, procurement reform, independent monitoring, and stronger accountability institutions.',
      source: 'UP CIDS',
      url:
          'https://cids.up.edu.ph/flood-control-fiasco-a-policy-reckoning-for-accountability-in-the-philippines/',
      category: 'Governance',
      kind: ArticleKind.analysis,
      author: 'Weena Gera',
      publishedDate: 'Oct 2, 2025',
      imagePath: 'assets/images/flood_control_up.jpg',
    ),

    Article(
      id: 7,
      title:
          'Poverty in the Philippines, getting better or Worse?',
      summary:
          'An overview of poverty in the Philippines discussing rural livelihoods, education, disasters, housing, nutrition, child labor, and approaches intended to reduce poverty.',
      source: 'Catholic Connect Foundation',
      url:
          'https://catholicconnect.care/poverty-in-the-philippines-getting-better-or-worse/',
      category: 'Poverty',
      kind: ArticleKind.article,
      imagePath: 'assets/images/poverty_catholic.jpg',
    ),

    Article(
      id: 8,
      title:
          'PIDS: Despite PH economic gains, millions still vulnerable to poverty',
      summary:
          'INQUIRER.net report on PIDS findings that, despite economic gains, many Filipinos remain vulnerable to poverty and may be missed by conventional poverty measures and social-protection coverage.',
      source: 'INQUIRER.net',
      url:
          'https://newsinfo.inquirer.net/2174575/pids-despite-ph-economic-gains-millions-still-vulnerable-to-poverty',
      category: 'Poverty',
      kind: ArticleKind.article,
      publishedDate: 'Jan 29, 2026',
      imagePath: 'assets/images/poverty_pids.jpg',
    ),

    Article(
      id: 9,
      title:
          'Poverty in the Philippines: Causes, Constraints and Opportunities',
      summary:
          'Asian Development Bank publication examining poverty and inequality in the Philippines, the factors that constrain progress, and policy opportunities for reducing poverty.',
      source: 'Asian Development Bank',
      url:
          'https://www.adb.org/publications/poverty-philippines-causes-constraints-and-opportunities',
      category: 'Poverty',
      kind: ArticleKind.report,
      publishedDate: 'Dec 2009',
      imagePath: 'assets/images/poverty_adb.jpg',
    ),

    Article(
      id: 10,
      title:
          "A Farmer's Legacy and the Future of Philippine Agriculture",
      summary:
          'PCAARRD discussion of aging farmers, rising production costs, low farm income, youth participation, mechanization, smart farming, and long-term agricultural productivity.',
      source: 'DOST-PCAARRD ISP Platform',
      url:
          'https://ispweb.pcaarrd.dost.gov.ph/a-farmers-legacy-and-the-future-of-philippine-agriculture/',
      category: 'Agriculture',
      kind: ArticleKind.article,
      author: 'SERD Personnel Editor',
      publishedDate: 'Sep 1, 2025',
      imagePath: 'assets/images/farmer_legacy.jpg',
    ),

    Article(
      id: 11,
      title:
          "Filipino farmers' profits disappear, and hunger looms",
      summary:
          'The New Humanitarian analysis of how rising farm-input costs, debt, food inflation, and climate pressures squeeze Filipino farmers\' incomes and intensify concerns about hunger.',
      source: 'The New Humanitarian',
      url:
          'https://www.thenewhumanitarian.org/analysis/2023/07/27/Filipino-farmers-profits-hunger-looms',
      category: 'Agriculture',
      kind: ArticleKind.analysis,
      author: 'Michael Beltran and Thin Lei Win',
      publishedDate: 'Jul 27, 2023',
      imagePath: 'assets/images/filipino_farmers.jpg',
    ),

    Article(
      id: 12,
      title:
          'Beyond infrastructure, corruption takes root in agriculture',
      summary:
          'INQUIRER.net report examining corruption risks and policy failures in agriculture, including concerns around food importation, smuggling, and governance.',
      source: 'INQUIRER.net',
      url:
          'https://newsinfo.inquirer.net/2273323/beyond-infrastructure-corruption-takes-root-in-agriculture',
      category: 'Agriculture',
      kind: ArticleKind.article,
      publishedDate: 'Jul 29, 2026',
      imagePath: 'assets/images/agriculture_corruption.jpg',
    ),
  ];

  Future<List<Article>> getAllArticles() async {
    return List<Article>.unmodifiable(_articles);
  }

  Future<SourceMetadata> getLiveMetadata(
    Article article,
  ) async {
    final cached = _metadataCache[article.url];

    if (cached != null) {
      return cached;
    }

    final uri = Uri.parse(metadataApi).replace(
      queryParameters: <String, String>{
        'url': article.url,
      },
    );

    try {
      final response = await _client
          .get(
            uri,
            headers: const {
              'Accept': 'application/json',
            },
          )
          .timeout(
            const Duration(seconds: 15),
          );

      if (response.statusCode != 200) {
        throw ArticleServiceException(
          'Metadata service returned status ${response.statusCode}.',
        );
      }

      final decoded = jsonDecode(response.body);

      if (decoded is! Map<String, dynamic>) {
        throw const ArticleServiceException(
          'Unexpected metadata response.',
        );
      }

      if (decoded['status']?.toString() != 'success') {
        throw const ArticleServiceException(
          'Live source metadata is temporarily unavailable.',
        );
      }

      final metadata =
          SourceMetadata.fromMicrolink(decoded);

      _metadataCache[article.url] = metadata;

      return metadata;
    } on TimeoutException {
      throw const ArticleServiceException(
        'Live source preview timed out. The saved article information is still available.',
      );
    } on FormatException {
      throw const ArticleServiceException(
        'The metadata service returned unreadable data.',
      );
    } on http.ClientException {
      throw const ArticleServiceException(
        'Could not connect to the live metadata service.',
      );
    }
  }

  void dispose() {
    _client.close();
  }
}

class ArticleServiceException implements Exception {
  const ArticleServiceException(
    this.message,
  );

  final String message;

  @override
  String toString() {
    return message;
  }
}
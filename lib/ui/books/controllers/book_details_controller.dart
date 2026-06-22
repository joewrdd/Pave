import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:palette_generator/palette_generator.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:pave/data/models/books/book_model.dart';
import 'package:pave/data/repositories/books/i_books_repository.dart';
import 'package:pave/data/repositories/saved_books/saved_books_repository.dart';
import 'package:pave/data/shared/controller/base_controller.dart';
import 'package:pave/infra/logging/logger.dart';
import 'package:pave/routes/routes.dart';
import 'package:pave/ui/shared/widgets/pave_auth_prompt.dart';
import 'package:pave/ui/shared/widgets/pave_book_rail.dart' show RailStatus;
import 'package:pave/ui/shared/widgets/pave_confetti.dart';

class BookDetailsController extends BaseController {
  BookDetailsController({
    required IBooksRepository books,
    required SavedBooksRepository saved,
    required BookModel initial,
  })  : _books = books,
        _saved = saved,
        book = initial.obs {
    isSaved.value = isLoggedIn && _saved.isSaved(initial.id);
  }

  final IBooksRepository _books;
  final SavedBooksRepository _saved;

  final Rx<BookModel> book;
  final ScrollController scrollController = ScrollController();
  final Rxn<Color> accent = Rxn<Color>();
  final RxBool isSaved = false.obs;
  final RxList<BookModel> similar = <BookModel>[].obs;
  final Rx<RailStatus> similarStatus = RailStatus.loading.obs;
  final RxInt savedVersion = 0.obs;

  @override
  void onInit() {
    super.onInit();
    registerDisposer(scrollController.dispose);
    _extractColor(book.value);
    _enrich();
    _loadSimilar();
  }

  Future<void> _enrich() async {
    try {
      final enriched = await _books.details(book.value);
      book.value = enriched;
      if (accent.value == null) _extractColor(enriched);
    } catch (e) {
      // Non-fatal: keep the lean book we already have.
      LoggerService.warning('Book enrichment failed: $e', 'BookDetails');
    }
  }

  Future<void> _extractColor(BookModel b) async {
    if (!b.hasCover) return;
    try {
      final palette = await PaletteGenerator.fromImageProvider(
        CachedNetworkImageProvider(b.bestCover!),
        size: const Size(96, 144),
        maximumColorCount: 8,
      );
      accent.value = palette.vibrantColor?.color ??
          palette.lightVibrantColor?.color ??
          palette.dominantColor?.color ??
          palette.mutedColor?.color;
    } catch (e) {
      // Non-fatal: the screen falls back to the neon accent.
      LoggerService.warning('Cover color extraction failed: $e', 'BookDetails');
    }
  }

  Future<void> _loadSimilar() async {
    similarStatus.value = RailStatus.loading;
    try {
      final s = await _books.similar(book.value, limit: 10);
      similar.assignAll(s);
      similarStatus.value =
          s.isEmpty ? RailStatus.empty : RailStatus.loaded;
    } catch (_) {
      similarStatus.value = RailStatus.error;
    }
  }

  Future<void> retrySimilar() => _loadSimilar();

  Future<void> toggleSave() async {
    if (!isLoggedIn) {
      await PaveAuthPrompt.show();
      return;
    }
    await _saved.toggle(book.value);
    isSaved.value = !isSaved.value;
    savedVersion.value++;
    // Celebrate the very first book on the shelf.
    if (isSaved.value && _saved.savedBooks().length == 1) PaveConfetti.burst();
  }

  bool isSavedBook(BookModel b) => isLoggedIn && _saved.isSaved(b.id);

  Future<void> toggleSaveBook(BookModel b) async {
    if (!isLoggedIn) {
      await PaveAuthPrompt.show();
      return;
    }
    await _saved.toggle(b);
    savedVersion.value++;
  }

  void openBook(BookModel b) =>
      Get.toNamed<dynamic>(CustomRoutes.bookDetails, arguments: b);

  Future<void> openPreview() async {
    final link = book.value.previewLink ?? book.value.infoLink;
    if (link == null) return;
    final uri = Uri.tryParse(link);
    if (uri != null) await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  bool get hasPreview =>
      book.value.previewLink != null || book.value.infoLink != null;

  @override
  void onClose() {
    book.close();
    accent.close();
    isSaved.close();
    similar.close();
    similarStatus.close();
    savedVersion.close();
    super.onClose();
  }
}

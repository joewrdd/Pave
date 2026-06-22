import 'package:pave/data/models/books/book_model.dart';

/// Local curated books. Used by the local AI recommender for its canonical
/// example answers and as an offline fallback. Covers are intentionally null
/// (the repo enriches with Open Library covers at runtime); [price] exists only
/// here since Open Library has none.
BookModel _b(
  String title,
  String author,
  List<String> categories, {
  String? desc,
  double? price,
  String? year,
}) =>
    BookModel(
      id: 'seed:${title.toLowerCase().replaceAll(RegExp('[^a-z0-9]+'), '-')}',
      title: title,
      authors: [author],
      categories: categories,
      description: desc,
      price: price,
      currencyCode: price != null ? 'USD' : null,
      publishedDate: year,
      source: 'seed',
    );

/// Curated answer sets keyed by intent topic (matched by the local recommender).
final Map<String, List<BookModel>> kSeedBookSets = {
  'habits': [
    _b('Tiny Habits', 'BJ Fogg', ['Self-Help', 'Habits'],
        desc: 'Tiny changes, designed to stick. The gentle cousin of Atomic Habits.',
        price: 13.99, year: '2019'),
    _b('Deep Work', 'Cal Newport', ['Productivity', 'Focus'],
        desc: 'Rules for focused success in a distracted world.',
        price: 14.99, year: '2016'),
    _b('The Power of Habit', 'Charles Duhigg', ['Self-Help', 'Psychology'],
        desc: 'Why we do what we do, and how to change it.',
        price: 12.99, year: '2012'),
    _b('Essentialism', 'Greg McKeown', ['Productivity', 'Focus'],
        desc: 'The disciplined pursuit of less, but better.',
        price: 14.49, year: '2014'),
  ],
  'cozy': [
    _b('Legends & Lattes', 'Travis Baldree', ['Fantasy', 'Cozy'],
        desc: 'An orc opens a coffee shop. Low stakes, high warmth.',
        price: 12.99, year: '2022'),
    _b('The House in the Cerulean Sea', 'TJ Klune', ['Fantasy', 'Cozy'],
        desc: 'A found family fable that feels like a warm blanket.',
        price: 13.49, year: '2020'),
    _b('A Psalm for the Wild-Built', 'Becky Chambers', ['Sci-Fi', 'Cozy'],
        desc: 'A tea monk and a robot ask what people need. Gentle and hopeful.',
        price: 11.99, year: '2021'),
  ],
  'dark_fantasy': [
    _b('The Black Company', 'Glen Cook', ['Fantasy', 'Dark'],
        desc: 'Grimdark told from the mercenaries on the ground.',
        price: 9.99, year: '1984'),
    _b('The Poppy War', 'R.F. Kuang', ['Fantasy', 'Dark'],
        desc: 'Military fantasy that goes to brutal, unforgettable places.',
        price: 12.99, year: '2018'),
    _b('The Blade Itself', 'Joe Abercrombie', ['Fantasy', 'Dark'],
        desc: 'Morally grey characters, razor dialogue, relentless grit.',
        price: 11.49, year: '2006'),
    _b('Ninth House', 'Leigh Bardugo', ['Fantasy', 'Dark'],
        desc: 'Secret societies and real magic with a sharp, haunted edge.',
        price: 13.99, year: '2019'),
  ],
  'discipline': [
    _b('Discipline Is Destiny', 'Ryan Holiday', ['Self-Help', 'Stoicism'],
        desc: 'Short, punchy stoic case for self mastery.',
        price: 13.99, year: '2022'),
    _b('Make Your Bed', 'William H. McRaven', ['Self-Help', 'Short'],
        desc: 'Tiny disciplines that change everything. A read for one sitting.',
        price: 9.99, year: '2017'),
    _b('The War of Art', 'Steven Pressfield', ['Creativity', 'Short'],
        desc: 'Beat resistance and do the work. Brief and bracing.',
        price: 10.99, year: '2002'),
  ],
};

/// A general fallback / trending-ish set when the network is down.
final List<BookModel> kSeedTrending = [
  _b('Atomic Habits', 'James Clear', ['Self-Help', 'Habits'],
      desc: 'An easy and proven way to build good habits and break bad ones.',
      price: 14.99, year: '2018'),
  _b('Project Hail Mary', 'Andy Weir', ['Sci-Fi', 'Adventure'],
      desc: 'A lone astronaut, an impossible problem, and a delightful friend.',
      price: 15.99, year: '2021'),
  _b('The Midnight Library', 'Matt Haig', ['Fiction', 'Reflective'],
      desc: 'Between life and death is a library of the lives you could live.',
      price: 13.49, year: '2020'),
  _b('Dune', 'Frank Herbert', ['Sci-Fi', 'Epic'],
      desc: 'The desert planet epic that defined modern science fiction.',
      price: 9.99, year: '1965'),
  _b('Sapiens', 'Yuval Noah Harari', ['History', 'Big Ideas'],
      desc: 'A brief history of humankind, told with sweep and wit.',
      price: 16.99, year: '2011'),
  _b('The Alchemist', 'Paulo Coelho', ['Fiction', 'Philosophy'],
      desc: 'A shepherd, a personal legend, and the language of omens.',
      price: 11.99, year: '1988'),
];

final List<BookModel> kAllSeedBooks = [
  ...kSeedBookSets.values.expand((e) => e),
  ...kSeedTrending,
];

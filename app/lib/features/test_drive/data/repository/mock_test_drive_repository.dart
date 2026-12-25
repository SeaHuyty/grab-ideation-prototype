import '../../../../core/locale/localized_text.dart';
import '../models/driver_story.dart';
import '../models/test_drive_event.dart';
import 'test_drive_repository.dart';

/// Sample data. The dates are the ones printed on the posters.
class MockTestDriveRepository implements TestDriveRepository {
  const MockTestDriveRepository();

  static const _grabOffice = LocalizedText(
    en: 'Grab head office',
    km: 'ការិយាល័យកណ្តាល Grab',
  );
  static const _bring = LocalizedText(
    en: 'Driving licence and ID card',
    km: 'ប័ណ្ណបើកបរ និងអត្តសញ្ញាណប័ណ្ណ',
  );
  static const _hours = '8:00–17:00';
  // TODO: replace with the exact office address or a Google Maps place.
  static const _mapsQuery = 'Grab office Phsar Sorya Phnom Penh';

  @override
  Future<List<TestDriveEvent>> getEvents() async => [
    TestDriveEvent(
      id: 'wego-chetak',
      poster: 'assets/images/test_drive/poster_wego_chetak.jpg',
      title: const LocalizedText(
        en: 'WEGO tuk-tuk and Chetak moto test drive',
        km: 'សាកល្បងបើករ៉ឺម៉ក WEGO និងម៉ូតូ Chetak',
      ),
      place: _grabOffice,
      endDate: DateTime(2026, 12, 4),
      hours: _hours,
      models: const LocalizedText(
        en: 'WEGO tuk-tuk, Chetak moto',
        km: 'WEGO រ៉ឺម៉ក, Chetak ម៉ូតូ',
      ),
      bookingNeeded: false,
      bring: _bring,
      mapsQuery: _mapsQuery,
    ),
    TestDriveEvent(
      id: 'yadea',
      poster: 'assets/images/test_drive/poster_yadea.jpg',
      title: const LocalizedText(
        en: 'YADEA electric moto test drive',
        km: 'សាកល្បងបើកម៉ូតូអគ្គិសនី YADEA',
      ),
      place: _grabOffice,
      startDate: DateTime(2026, 8, 17),
      endDate: DateTime(2026, 8, 19),
      hours: _hours,
      models: const LocalizedText(
        en: 'YADEA electric moto',
        km: 'ម៉ូតូអគ្គិសនី YADEA',
      ),
      bookingNeeded: false,
      bring: _bring,
      mapsQuery: _mapsQuery,
    ),
    TestDriveEvent(
      id: 'niu',
      poster: 'assets/images/test_drive/poster_niu.jpg',
      title: const LocalizedText(
        en: 'NIU electric moto test drive',
        km: 'សាកល្បងបើកម៉ូតូអគ្គិសនី NIU',
      ),
      place: _grabOffice,
      startDate: DateTime(2026, 8, 10),
      endDate: DateTime(2026, 8, 12),
      hours: _hours,
      models: const LocalizedText(
        en: 'NIU electric moto',
        km: 'ម៉ូតូអគ្គិសនី NIU',
      ),
      bookingNeeded: false,
      bring: _bring,
      mapsQuery: _mapsQuery,
    ),
  ];

  // TODO: get the owners' permission for the videos and cover pictures.
  // Titles use \n so that a Khmer line never breaks in the middle of a word.
  @override
  Future<List<DriverStory>> getStories() async => const [
    DriverStory(
      id: 'yadea-e8',
      title: LocalizedText(
        en: 'YADEA E8: up to 200 km\non one charge',
        km: 'YADEA E8៖ សាកម្តង\nជិះបានដល់ 200 គ.ម',
      ),
      source: LocalizedText(
        en: 'Business Cambodia · EV moto',
        km: 'Business Cambodia · ម៉ូតូ EV',
      ),
      duration: '12:32',
      thumbnail: 'assets/images/test_drive/video_yadea_e8.jpg',
      videoUrl: 'https://youtu.be/Ai7UUW4wOAw',
    ),
    DriverStory(
      id: 'wego',
      title: LocalizedText(
        en: 'WEGO tuk-tuk: up to 213 km\non one charge',
        km: 'រ៉ឺម៉ក WEGO៖ សាកម្តង\nបើកបានដល់ 213 គ.ម',
      ),
      source: LocalizedText(en: 'Bajaj · Tuk-tuk', km: 'Bajaj · រ៉ឺម៉ក'),
      duration: '0:46',
      thumbnail: 'assets/images/test_drive/video_wego.jpg',
      videoUrl: 'https://youtu.be/OEUDc_jpWu0',
    ),
    DriverStory(
      id: 'byd-sealion6',
      title: LocalizedText(
        en: 'BYD Sealion 6 EV: charge\nin about 9 minutes',
        km: 'BYD Sealion 6 EV៖\nសាកប្រហែល 9 នាទី',
      ),
      source: LocalizedText(
        en: 'Square Car · EV car',
        km: 'Square Car · ឡាន EV',
      ),
      duration: '11:51',
      thumbnail: 'assets/images/test_drive/video_byd_sealion6.jpg',
      videoUrl: 'https://youtu.be/hAoIEptf1p8',
    ),
    DriverStory(
      id: 'onion-x3-story',
      title: LocalizedText(
        en: 'He changed his mind about\nEV motos',
        km: 'គាត់ប្តូរគំនិត\nអំពីម៉ូតូ EV',
      ),
      source: LocalizedText(en: 'ONiON · EV moto', km: 'ONiON · ម៉ូតូ EV'),
      duration: '1:31',
      thumbnail: 'assets/images/test_drive/video_onion_x3_story.jpg',
      videoUrl: 'https://youtu.be/zYlXNs5IFCw',
    ),
    DriverStory(
      id: 'yadea-showroom',
      title: LocalizedText(
        en: 'A look inside\nthe YADEA showroom',
        km: 'ចូលមើលម៉ូតូ EV\nនៅហាង YADEA',
      ),
      source: LocalizedText(en: 'Ptric · EV moto', km: 'Ptric · ម៉ូតូ EV'),
      duration: '3:47',
      thumbnail: 'assets/images/test_drive/video_yadea_showroom.jpg',
      videoUrl: 'https://youtu.be/SYjy8uhB60M',
    ),
    DriverStory(
      id: 'niu-intro',
      title: LocalizedText(
        en: 'Meet the NIU electric moto',
        km: 'ស្គាល់ម៉ូតូអគ្គិសនី NIU',
      ),
      source: LocalizedText(
        en: 'Sony NIU Cambodia · EV moto',
        km: 'Sony NIU Cambodia · ម៉ូតូ EV',
      ),
      duration: '0:35',
      thumbnail: 'assets/images/test_drive/video_niu_intro.jpg',
      videoUrl: 'https://youtu.be/Kk9wPD8Cd8E',
    ),
    DriverStory(
      id: 'niu-closeup',
      title: LocalizedText(
        en: 'See a NIU electric moto\nup close',
        km: 'មើលម៉ូតូអគ្គិសនី NIU\nឱ្យកាន់តែច្បាស់',
      ),
      source: LocalizedText(en: 'Ptric · EV moto', km: 'Ptric · ម៉ូតូ EV'),
      duration: '3:54',
      thumbnail: 'assets/images/test_drive/video_niu_closeup.jpg',
      videoUrl: 'https://youtu.be/rwlKOcHRGFs',
    ),
    DriverStory(
      id: 'aion-grab-driver',
      title: LocalizedText(
        en: 'This Grab driver saves\n\$300–\$500 a month',
        km: 'អ្នកបើក Grab ម្នាក់នេះ\nសន្សំបាន \$300–\$500/ខែ',
      ),
      source: LocalizedText(
        en: 'AION Cambodia · EV car',
        km: 'AION Cambodia · ឡាន EV',
      ),
      duration: '3:20',
      thumbnail: 'assets/images/test_drive/video_aion_grab_driver.jpg',
      videoUrl: 'https://youtu.be/boPvukTcD1k',
    ),
    DriverStory(
      id: 'mcar-five-reasons',
      title: LocalizedText(
        en: '5 reasons not to use\nan EV car',
        km: 'មូលហេតុ 5 ដែល\nមិនគួរប្រើឡាន EV',
      ),
      source: LocalizedText(en: 'MCAR · EV car', km: 'MCAR · ឡាន EV'),
      duration: '9:34',
      thumbnail: 'assets/images/test_drive/video_mcar_five_reasons.jpg',
      videoUrl: 'https://youtu.be/JeyRGrTFXuE',
    ),
    DriverStory(
      id: 'onion-tuktuk',
      title: LocalizedText(
        en: 'Charge at home or swap\nthe battery',
        km: 'សាកអាគុយនៅផ្ទះក៏បាន\nប្តូរអាគុយក៏បាន',
      ),
      source: LocalizedText(en: 'ONiON · Tuk-tuk', km: 'ONiON · រ៉ឺម៉ក'),
      duration: '0:35',
      thumbnail: 'assets/images/test_drive/video_onion_tuktuk.jpg',
      videoUrl: 'https://youtu.be/kgFmTtw7tas',
    ),
    DriverStory(
      id: 'byd-sealion5',
      title: LocalizedText(
        en: 'See the BYD Sealion 5 EV',
        km: 'ស្គាល់ឡាន BYD Sealion 5 EV',
      ),
      source: LocalizedText(en: 'Seng Long · EV car', km: 'Seng Long · ឡាន EV'),
      duration: '12:42',
      thumbnail: 'assets/images/test_drive/video_byd_sealion5.jpg',
      videoUrl: 'https://youtu.be/wF7Dm1gzkaM',
    ),
    DriverStory(
      id: 'grab-ev-driver',
      title: LocalizedText(
        en: 'Earn money as a Grab EV driver',
        km: 'រកចំណូលជាអ្នកបើកបរ Grab EV',
      ),
      source: LocalizedText(en: 'TAC · EV car', km: 'TAC · ឡាន EV'),
      duration: '2:14',
      thumbnail: 'assets/images/test_drive/video_grab_ev_driver.jpg',
      videoUrl: 'https://youtu.be/nBDxrBTTPSY',
    ),
    DriverStory(
      id: 'ev-vs-dream',
      title: LocalizedText(
        en: 'EV moto or Honda Dream:\nwhich one saves more?',
        km: 'ម៉ូតូ EV ឬ Honda Dream\nមួយណាចំណេញជាង?',
      ),
      source: LocalizedText(en: 'YTDevs · EV moto', km: 'YTDevs · ម៉ូតូ EV'),
      duration: '11:35',
      thumbnail: 'assets/images/test_drive/video_ev_vs_dream.jpg',
      videoUrl: 'https://youtu.be/jPNX9Jwc60M',
    ),
    DriverStory(
      id: 'onion-x3-ride',
      title: LocalizedText(
        en: 'ONiON X3 Pro: up to 150 km\non one charge',
        km: 'ONiON X3 Pro៖ សាកម្តង\nជិះបានដល់ 150 គ.ម',
      ),
      source: LocalizedText(en: 'ONiON · EV moto', km: 'ONiON · ម៉ូតូ EV'),
      duration: '0:49',
      thumbnail: 'assets/images/test_drive/video_onion_x3_ride.jpg',
      videoUrl: 'https://youtu.be/d38EF1j3fCM',
    ),
  ];
}

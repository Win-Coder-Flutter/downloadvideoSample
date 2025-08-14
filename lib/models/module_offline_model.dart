class ModuleOfflineModel {
  int id;
  String titleEn;
  String titleMm;
  List<LessonOfflineModel> lessons;
  List<QuizOfflineModel> quizzes;

  ModuleOfflineModel({
    required this.id,
    required this.titleEn,
    required this.titleMm,
    required this.lessons,
    required this.quizzes,
  });

  factory ModuleOfflineModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return ModuleOfflineModel(
        id: 0,
        titleEn: '',
        titleMm: '',
        lessons: [],
        quizzes: [],
      );
    }
    return ModuleOfflineModel(
      id: json['id'] ?? 0,
      titleEn: json['title_en'] ?? '',
      titleMm: json['title_mm'] ?? '',
      lessons:
          (json['lessons'] as List?)
              ?.map(
                (e) => LessonOfflineModel.fromJson(e as Map<String, dynamic>?),
              )
              .toList() ??
          [],
      quizzes:
          (json['quizzes'] as List?)
              ?.map(
                (e) => QuizOfflineModel.fromJson(e as Map<String, dynamic>?),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title_en': titleEn,
      'title_mm': titleMm,
      'lessons': lessons.map((e) => e.toJson()).toList(),
      'quizzes': quizzes.map((e) => e.toJson()).toList(),
    };
  }
}

class LessonOfflineModel {
  int id;
  String titleEn;
  String titleMm;
  String descriptionEn;
  String descriptionMm;
  String thumbnail;
  String videoUrl;

  /// Local file path after download
  String? localVideoPath;

  LessonOfflineModel({
    required this.id,
    required this.titleEn,
    required this.titleMm,
    required this.descriptionEn,
    required this.descriptionMm,
    required this.thumbnail,
    required this.videoUrl,
    this.localVideoPath,
  });

  factory LessonOfflineModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return LessonOfflineModel(
        id: 0,
        titleEn: '',
        titleMm: '',
        descriptionEn: '',
        descriptionMm: '',
        thumbnail: '',
        videoUrl: '',
      );
    }
    return LessonOfflineModel(
      id: json['id'] ?? 0,
      titleEn: json['title_en'] ?? '',
      titleMm: json['title_mm'] ?? '',
      descriptionEn: json['description_en'] ?? '',
      descriptionMm: json['description_mm'] ?? '',
      thumbnail: json['thumbnail'] ?? '',
      videoUrl: json['video_url'] ?? '',
      localVideoPath: json['local_video_path'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title_en': titleEn,
      'title_mm': titleMm,
      'description_en': descriptionEn,
      'description_mm': descriptionMm,
      'thumbnail': thumbnail,
      'video_url': videoUrl,
      'local_video_path': localVideoPath,
    };
  }
}

class QuizOfflineModel {
  int id;
  String titleEn;
  String titleMm;
  String descriptionEn;
  String descriptionMm;
  List<QuestionOfflineModel> questions;

  QuizOfflineModel({
    required this.id,
    required this.titleEn,
    required this.titleMm,
    required this.descriptionEn,
    required this.descriptionMm,
    required this.questions,
  });

  factory QuizOfflineModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return QuizOfflineModel(
        id: 0,
        titleEn: '',
        titleMm: '',
        descriptionEn: '',
        descriptionMm: '',
        questions: [],
      );
    }
    return QuizOfflineModel(
      id: json['id'] ?? 0,
      titleEn: json['title_en'] ?? '',
      titleMm: json['title_mm'] ?? '',
      descriptionEn: json['description_en'] ?? '',
      descriptionMm: json['description_mm'] ?? '',
      questions:
          (json['questions'] as List?)
              ?.map(
                (e) =>
                    QuestionOfflineModel.fromJson(e as Map<String, dynamic>?),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title_en': titleEn,
      'title_mm': titleMm,
      'description_en': descriptionEn,
      'description_mm': descriptionMm,
      'questions': questions.map((e) => e.toJson()).toList(),
    };
  }
}

class QuestionOfflineModel {
  int id;
  String nameEn;
  String nameMm;
  List<AnswerOfflineModel> answers;

  QuestionOfflineModel({
    required this.id,
    required this.nameEn,
    required this.nameMm,
    required this.answers,
  });

  factory QuestionOfflineModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return QuestionOfflineModel(id: 0, nameEn: '', nameMm: '', answers: []);
    }
    return QuestionOfflineModel(
      id: json['id'] ?? 0,
      nameEn: json['name_en'] ?? '',
      nameMm: json['name_mm'] ?? '',
      answers:
          (json['answers'] as List?)
              ?.map(
                (e) => AnswerOfflineModel.fromJson(e as Map<String, dynamic>?),
              )
              .toList() ??
          [],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_en': nameEn,
      'name_mm': nameMm,
      'answers': answers.map((e) => e.toJson()).toList(),
    };
  }
}

class AnswerOfflineModel {
  int id;
  String nameEn;
  String nameMm;
  int isCorrect;

  AnswerOfflineModel({
    required this.id,
    required this.nameEn,
    required this.nameMm,
    required this.isCorrect,
  });

  factory AnswerOfflineModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return AnswerOfflineModel(id: 0, nameEn: '', nameMm: '', isCorrect: 0);
    }
    return AnswerOfflineModel(
      id: json['id'] ?? 0,
      nameEn: json['name_en'] ?? '',
      nameMm: json['name_mm'] ?? '',
      isCorrect: json['is_correct'] ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name_en': nameEn,
      'name_mm': nameMm,
      'is_correct': isCorrect,
    };
  }
}

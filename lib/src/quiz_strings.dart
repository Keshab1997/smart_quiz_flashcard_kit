class QuizStrings {
  final String nextLabel;
  final String submitExamLabel;
  final String explanationLabel;
  final String scoreCardTitle;
  final String correctLabel;
  final String wrongLabel;
  final String skippedLabel;
  final String negativeMarkNote;
  final String tapToFlipHint;
  final String rateHardLabel;
  final String rateGoodLabel;
  final String rateEasyLabel;
  final String shareScoreLabel;

  const QuizStrings({
    this.nextLabel = 'Next',
    this.submitExamLabel = 'Finish Quiz',
    this.explanationLabel = 'Explanation',
    this.scoreCardTitle = 'Exam Result',
    this.correctLabel = 'Correct',
    this.wrongLabel = 'Wrong',
    this.skippedLabel = 'Skipped',
    this.negativeMarkNote = 'Negative marking applied',
    this.tapToFlipHint = 'Tap card to reveal answer',
    this.rateHardLabel = 'Hard',
    this.rateGoodLabel = 'Good',
    this.rateEasyLabel = 'Easy',
    this.shareScoreLabel = 'Share Scorecard',
  });

  const QuizStrings.bn({
    this.nextLabel = 'পরবর্তী',
    this.submitExamLabel = 'পরীক্ষা শেষ করুন',
    this.explanationLabel = 'ব্যাখ্যা',
    this.scoreCardTitle = 'পরীক্ষার ফলাফল',
    this.correctLabel = 'সঠিক',
    this.wrongLabel = 'ভুল',
    this.skippedLabel = 'বাদ দেওয়া',
    this.negativeMarkNote = 'নেগেটিভ মার্কিং প্রযোজ্য',
    this.tapToFlipHint = 'উত্তর দেখতে কার্ডে ট্যাপ করুন',
    this.rateHardLabel = 'কঠিন',
    this.rateGoodLabel = 'মাঝারি',
    this.rateEasyLabel = 'সহজ',
    this.shareScoreLabel = 'রেজাল্ট শেয়ার করুন',
  });
}

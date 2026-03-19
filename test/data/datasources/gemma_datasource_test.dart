// ============================================================
// [Test — RED phase] GemmaDataSourceImpl Unit Tests
//
// Tests the on-device AI data source, including:
//   1. isAvailable() returns false (stub implementation)
//   2. process() with task=summarize produces a non-empty result
//      shorter than the input (extractive summarization)
//   3. process() with task=extractTasks from bullet-list input
//      extracts the bullet items into a JSON array
//   4. process() with task=extractTasks from plain-text input
//      falls back to sentence extraction
//   5. process() with task=summarize on a single short sentence
//      returns the sentence (or a truncation of it)
//   6. process() with task=changeTone falls back to extractiveSummarize
//
// Private methods (_extractiveSummarize, _extractTasksFallback) are
// tested exclusively through the public process() API, observing
// only externally visible behavior.
// ============================================================

import 'package:flutter_test/flutter_test.dart';
import 'package:noteai/core/constants/app_constants.dart';
import 'package:noteai/data/datasources/local/gemma_datasource.dart';

void main() {
  group('GemmaDataSourceImpl', () {
    late GemmaDataSourceImpl dataSource;

    setUp(() {
      dataSource = GemmaDataSourceImpl();
    });

    // ── isAvailable() ─────────────────────────────────────────

    group('isAvailable()', () {
      test(
        'returns false because flutter_gemma is not yet integrated',
        () async {
          final result = await dataSource.isAvailable();
          expect(result, isFalse);
        },
      );
    });

    // ── process() with task=summarize ─────────────────────────

    group('process() with AiTask.summarize', () {
      test(
        'returns a non-empty result for multi-sentence input',
        () async {
          const text =
              'First sentence is very important. '
              'The middle sentence provides details about the topic. '
              'The last sentence concludes the argument clearly.';

          final result = await dataSource.process(
            prompt: text,
            task: AiTask.summarize,
          );

          expect(result, isNotEmpty);
        },
      );

      test(
        'result is shorter than the original multi-sentence input',
        () async {
          const text =
              'Alpha sentence is the first and most critical one. '
              'Beta sentence provides supporting details about the subject. '
              'Gamma sentence adds more context that is less important. '
              'Delta sentence is also present here with extra words added. '
              'Epsilon sentence concludes the discussion with a final point.';

          final result = await dataSource.process(
            prompt: text,
            task: AiTask.summarize,
          );

          expect(result.length, lessThan(text.length),
              reason: 'Extractive summary must be shorter than original');
        },
      );

      test(
        'result for single short sentence falls back to truncation',
        () async {
          // Only one sentence shorter than 20 chars → sentences list is empty
          // after the where() filter → fallback to substring
          const shortText = 'Hi.';

          final result = await dataSource.process(
            prompt: shortText,
            task: AiTask.summarize,
          );

          // Fallback returns up to 150 chars of the original
          expect(result, isNotEmpty);
          expect(result.length, lessThanOrEqualTo(150));
        },
      );

      test(
        'result for long single-sentence text returns a truncated version',
        () async {
          // One sentence > 20 chars but no sentence separator → only one item
          final longSingleSentence = 'This is a very long single sentence that never ends and just keeps going on and on.';

          final result = await dataSource.process(
            prompt: longSingleSentence,
            task: AiTask.summarize,
          );

          expect(result, isNotEmpty);
        },
      );
    });

    // ── process() with task=extractTasks ─────────────────────

    group('process() with AiTask.extractTasks', () {
      test(
        'extracts bullet items into a JSON array string',
        () async {
          const text = '''
- Buy groceries from the store
- Call the doctor for an appointment
- Send the report to Sarah
''';

          final result = await dataSource.process(
            prompt: text,
            task: AiTask.extractTasks,
          );

          // Result should be a JSON array format
          expect(result, startsWith('['));
          expect(result, endsWith(']'));
          expect(result, contains('Buy groceries from the store'));
          expect(result, contains('Call the doctor for an appointment'));
          expect(result, contains('Send the report to Sarah'));
        },
      );

      test(
        'handles asterisk bullet points',
        () async {
          const text = '''
* Task one to complete today
* Task two for tomorrow
''';

          final result = await dataSource.process(
            prompt: text,
            task: AiTask.extractTasks,
          );

          expect(result, contains('Task one to complete today'));
          expect(result, contains('Task two for tomorrow'));
        },
      );

      test(
        'handles numbered list items',
        () async {
          const text = '''
1. First item on the list
2. Second item to handle
3. Third item for later
''';

          final result = await dataSource.process(
            prompt: text,
            task: AiTask.extractTasks,
          );

          expect(result, contains('First item on the list'));
        },
      );

      test(
        'falls back to sentence extraction for plain prose text',
        () async {
          const text =
              'Finish the quarterly report by Friday. '
              'Schedule the team meeting for next Monday. '
              'Review the pull requests before end of day.';

          final result = await dataSource.process(
            prompt: text,
            task: AiTask.extractTasks,
          );

          // Even without bullets, must return a non-empty JSON array
          expect(result, isNotEmpty);
          expect(result, startsWith('['));
        },
      );

      test(
        'returns non-empty result for empty-looking content without bullets',
        () async {
          const text = 'This is just a regular sentence without tasks.';

          final result = await dataSource.process(
            prompt: text,
            task: AiTask.extractTasks,
          );

          expect(result, isNotEmpty);
        },
      );
    });

    // ── process() fallback for non-handled tasks ──────────────

    group('process() with AiTask.changeTone (unhandled → fallback)', () {
      test(
        'falls back to extractive summarize for changeTone task',
        () async {
          const text =
              'Please change the tone of this important message. '
              'The second sentence provides more context. '
              'The final sentence ends the content clearly.';

          final result = await dataSource.process(
            prompt: text,
            task: AiTask.changeTone,
          );

          // Falls through to _extractiveSummarize() via the switch default
          expect(result, isNotEmpty);
        },
      );
    });

    // ── process() correctness invariants ─────────────────────

    group('process() output invariants', () {
      test(
        'never returns null (always returns a String)',
        () async {
          final result = await dataSource.process(
            prompt: 'Any content here that is at least some words long.',
            task: AiTask.summarize,
          );

          // ignore: unnecessary_type_check
          expect(result, isA<String>());
        },
      );

      test(
        'handles input with no sentence terminators',
        () async {
          const text = 'No punctuation in this text at all just words';

          final result = await dataSource.process(
            prompt: text,
            task: AiTask.summarize,
          );

          expect(result, isNotEmpty);
        },
      );
    });
  });
}

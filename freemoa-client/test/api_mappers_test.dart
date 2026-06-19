import 'package:flutter_test/flutter_test.dart';
import 'package:web_server_project/data/api_mappers.dart';
import 'package:web_server_project/models/domain_models.dart';

void main() {
  group('projectFromJson', () {
    test('uses recruitDeadline from wrapped project response', () {
      final project = projectFromJson({
        'data': {
          'id': 12,
          'title': 'ERP 고도화',
          'recruitDeadline': '2026-09-30',
          'employmentType': 'OUTSOURCING',
          'budget': 10000000,
        },
      });

      expect(project.id, 12);
      expect(project.recruitDeadline, DateTime(2026, 9, 30));
      expect(project.employmentType, EmploymentType.outsourcing);
      expect(project.budget, 1000);
    });

    test('keeps skills from wrapper around nested project response', () {
      final project = projectFromJson({
        'data': {
          'project': {
            'id': 21,
            'title': '앱 리뉴얼',
            'employmentType': 'OUTSOURCING',
          },
          'skills': [
            'Flutter',
            {'skillName': 'Riverpod'},
          ],
        },
      });

      expect(project.id, 21);
      expect(project.requiredTechStackTags, ['Flutter', 'Riverpod']);
    });
  });

  group('applicationFromJson', () {
    test(
      'reads developer application with nested project and onsite detail',
      () {
        final application = applicationFromJson({
          'id': 4,
          'project': {
            'id': 9,
            'title': '상주 프로젝트',
            'recruitDeadline': '2026-08-20',
            'employmentType': 'ONSITE',
          },
          'developer': {'id': 2, 'name': '김개발'},
          'applicationContent': '상주로 투입 가능합니다.',
          'onsiteApplicationDetail': {
            'workDurationDays': 90,
            'proposedAmount': 7000000,
          },
        }, fallbackDeveloperId: 2);

        expect(application.projectId, 9);
        expect(application.developerId, 2);
        expect(application.developerName, '김개발');
        expect(application.applicationContent, '상주로 투입 가능합니다.');
        expect(application.detail, isA<OnsiteApplicationDetail>());
        expect(application.workPeriodLabel, '90일');
        expect(application.proposedAmountLabel, '700만원');
      },
    );

    test('reads wrapped developer application detail content', () {
      final application = applicationFromJson(
        {
          'data': {
            'application': {
              'applicationId': 13,
              'projectId': 9,
              'applicationContent': '제가 작성한 상세 지원 내용입니다.',
              'onsiteApplicationDetail': {
                'workDurationDays': 45,
                'proposedAmount': 5000000,
              },
            },
          },
        },
        fallbackDeveloperId: 2,
        fallbackEmploymentType: EmploymentType.onsite,
      );

      expect(application.id, 13);
      expect(application.applicationContent, '제가 작성한 상세 지원 내용입니다.');
      expect(application.detail, isA<OnsiteApplicationDetail>());
      expect(application.workPeriodLabel, '45일');
      expect(application.proposedAmountLabel, '500만원');
    });

    test('reads onsite application amount aliases from list rows', () {
      final application = applicationFromJson(
        {
          'applicationId': 17,
          'projectId': 11,
          'applicationContent': '상주 지원합니다.',
          'workDurationDays': 60,
          'amount': 9000000,
        },
        fallbackDeveloperId: 2,
        fallbackEmploymentType: EmploymentType.onsite,
      );

      expect(application.detail, isA<OnsiteApplicationDetail>());
      expect(application.workPeriodLabel, '60일');
      expect(application.proposedAmountLabel, '900만원');
    });

    test('uses route project id fallback for client applicant list rows', () {
      final application = applicationFromJson(
        {
          'applicationId': 7,
          'developerName': '박지원',
          'applicationContent': '도급으로 진행하겠습니다.',
          'outsourcingApplicationDetail': {
            'skillType': 'DEVELOPER',
            'careerLevel': 'MID',
            'headcount': 2,
            'wagePerPerson': 3000000,
          },
        },
        fallbackProjectId: 33,
        fallbackEmploymentType: EmploymentType.outsourcing,
      );

      expect(application.id, 7);
      expect(application.projectId, 33);
      expect(application.developerName, '박지원');
      expect(application.detail, isA<OutsourcingApplicationDetail>());
      expect(application.workPeriodLabel, '2명');
      expect(application.proposedAmountLabel, '600만원');
    });

    test('reads outsourcing total amount aliases from applicant list rows', () {
      final application = applicationFromJson(
        {
          'applicationId': 8,
          'developerName': '이도급',
          'headCount': 2,
          'totalAmount': 8000000,
        },
        fallbackProjectId: 34,
        fallbackEmploymentType: EmploymentType.outsourcing,
      );

      expect(application.detail, isA<OutsourcingApplicationDetail>());
      expect(application.workPeriodLabel, '2명');
      expect(application.proposedAmountLabel, '800만원');
    });
  });
}

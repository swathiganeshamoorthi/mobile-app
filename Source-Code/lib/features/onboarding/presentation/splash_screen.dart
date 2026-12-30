import 'package:charitysync/features/auth/domain/auth_repository.dart';
import 'package:charitysync/features/auth/presentation/login_screen.dart';
import 'package:charitysync/features/donations/domain/donation_repository.dart';
import 'package:charitysync/features/expenses/domain/expense_repository.dart';
import 'package:charitysync/features/projects/domain/project_repository.dart';
import 'package:flutter/material.dart';

class SplashScreen extends StatelessWidget {
  const SplashScreen({
    required this.authRepository,
    required this.projectRepository,
    required this.donationRepository,
    required this.expenseRepository,
    super.key,
  });

  final AuthRepository authRepository;
  final ProjectRepository projectRepository;
  final DonationRepository donationRepository;
  final ExpenseRepository expenseRepository;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      body: Stack(
        children: [
          const Positioned(
            top: -84,
            right: -74,
            child: _BackdropCircle(
              size: 250,
              color: Color(0xFFDCEFE5),
            ),
          ),
          const Positioned(
            bottom: 60,
            left: -98,
            child: _BackdropCircle(
              size: 210,
              color: Color(0xFFEAF2E9),
            ),
          ),
          SafeArea(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(28, 26, 28, 22),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const SizedBox(height: 8),
                          Column(
                            children: [
                              const _CharitySyncMark(),
                              const SizedBox(height: 25),
                              RichText(
                                text: const TextSpan(
                                  style: TextStyle(
                                    fontSize: 34,
                                    height: 1.14,
                                    letterSpacing: -1.15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                  children: [
                                    TextSpan(
                                      text: 'Charity',
                                      style: TextStyle(
                                        color: Color(0xFF20352D),
                                      ),
                                    ),
                                    TextSpan(
                                      text: 'Sync',
                                      style: TextStyle(
                                        color: Color(0xFF087F68),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 17),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 13,
                                  vertical: 8,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.white.withAlpha(210),
                                  borderRadius: BorderRadius.circular(30),
                                  border: Border.all(
                                    color: const Color(0xFFDDE9E1),
                                  ),
                                ),
                                child: const Text(
                                  'COMMUNITY  ·  COMPASSION  ·  CHANGE',
                                  style: TextStyle(
                                    color: Color(0xFF587066),
                                    fontSize: 9,
                                    letterSpacing: 1.15,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 30),
                              Text(
                                'Welcome to a\nkinder kind of giving.',
                                textAlign: TextAlign.center,
                                style: theme.textTheme.headlineMedium?.copyWith(
                                  color: const Color(0xFF20352D),
                                  fontSize: 29,
                                  height: 1.22,
                                  letterSpacing: -0.75,
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                              const SizedBox(height: 14),
                              const Padding(
                                padding: EdgeInsets.symmetric(horizontal: 6),
                                child: Text(
                                  'Find causes close to your heart, support your neighbors, and see how small acts can grow into something wonderful.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    color: Color(0xFF68786F),
                                    fontSize: 15,
                                    height: 1.6,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          Column(
                            children: [
                              SizedBox(
                                width: double.infinity,
                                height: 58,
                                child: FilledButton(
                                  key: const ValueKey('splash-get-started'),
                                  onPressed: () {
                                    Navigator.of(context).pushReplacement(
                                      MaterialPageRoute<void>(
                                        builder: (_) => LoginScreen(
                                          authRepository: authRepository,
                                          projectRepository: projectRepository,
                                          donationRepository: donationRepository,
                                          expenseRepository: expenseRepository,
                                        ),
                                      ),
                                    );
                                  },
                                  style: FilledButton.styleFrom(
                                    backgroundColor: const Color(0xFF087F68),
                                    foregroundColor: Colors.white,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(18),
                                    ),
                                    elevation: 3,
                                    shadowColor:
                                        const Color(0x40087F68),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Text(
                                        'Get started',
                                        style: TextStyle(
                                          fontSize: 16,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                      SizedBox(width: 10),
                                      Icon(Icons.arrow_forward_rounded),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(height: 17),
                              const Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Icon(
                                    Icons.favorite_rounded,
                                    color: Color(0xFFDA9D52),
                                    size: 15,
                                  ),
                                  SizedBox(width: 7),
                                  Text(
                                    'A little good goes a long way',
                                    style: TextStyle(
                                      color: Color(0xFF718077),
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _CharitySyncMark extends StatelessWidget {
  const _CharitySyncMark();

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 142,
      height: 142,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Container(
            width: 132,
            height: 132,
            decoration: BoxDecoration(
              color: Colors.white.withAlpha(155),
              shape: BoxShape.circle,
            ),
          ),
          Container(
            width: 100,
            height: 100,
            decoration: BoxDecoration(
              color: const Color(0xFF087F68),
              borderRadius: BorderRadius.circular(32),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x30087F68),
                  blurRadius: 22,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(
              Icons.volunteer_activism_rounded,
              size: 54,
              color: Colors.white,
            ),
          ),
          Positioned(
            top: 10,
            right: 3,
            child: Container(
              width: 35,
              height: 35,
              decoration: const BoxDecoration(
                color: Color(0xFFFFD18B),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.favorite_rounded,
                color: Color(0xFF8A5723),
                size: 18,
              ),
            ),
          ),
          Positioned(
            bottom: 10,
            left: 3,
            child: Container(
              width: 29,
              height: 29,
              decoration: const BoxDecoration(
                color: Color(0xFFE6DFFF),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.auto_awesome_rounded,
                color: Color(0xFF6950A1),
                size: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BackdropCircle extends StatelessWidget {
  const _BackdropCircle({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color.withAlpha(115),
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class LandingPage extends StatelessWidget {
  const LandingPage({super.key});

  @override
  Widget build(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Scaffold(
      backgroundColor: Colors.white,
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            expandedHeight: 0,
            floating: true,
            backgroundColor: Colors.white,
            elevation: 0,
            actions: [
              if (!isSmallScreen) ...[
                TextButton(
                  onPressed: () => context.go('/auth/login'),
                  child: Text(
                    'Sign In',
                    style: TextStyle(
                      color: const Color(0xFF14B8A6),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Container(
                  margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFF14B8A6), Color(0xFF06B6D4)],
                    ),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: ElevatedButton(
                    onPressed: () => context.go('/auth/register'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.transparent,
                      shadowColor: Colors.transparent,
                      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                    ),
                    child: const Text('Get Started'),
                  ),
                ),
                const SizedBox(width: 8),
              ] else
                IconButton(
                  icon: const Icon(Icons.menu, color: Color(0xFF14B8A6)),
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (context) => Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          ListTile(
                            leading: const Icon(Icons.login),
                            title: const Text('Sign In'),
                            onTap: () => context.go('/auth/login'),
                          ),
                          ListTile(
                            leading: const Icon(Icons.app_registration),
                            title: const Text('Get Started'),
                            onTap: () => context.go('/auth/register'),
                          ),
                        ],
                      ),
                    );
                  },
                ),
            ],
          ),
          SliverToBoxAdapter(
            child: Column(
              children: [
                _HeroSection(context),
                const SizedBox(height: 80),
                _FeaturesSection(),
                const SizedBox(height: 80),
                _HowItWorksSection(),
                const SizedBox(height: 80),
                _CTASection(context),
                const SizedBox(height: 80),
                _Footer(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _HeroSection(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 900;

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: 24,
        vertical: isSmallScreen ? 40 : 80,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFFECFDF5), // teal-50
            Color(0xFFECFEFF), // cyan-50
          ],
        ),
      ),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: isSmallScreen
              ? Column(
                  children: [
                    _HeroContent(context, isSmallScreen: true),
                    const SizedBox(height: 40),
                    _HeroImage(context),
                  ],
                )
              : Row(
                  children: [
                    Expanded(child: _HeroContent(context)),
                    const SizedBox(width: 60),
                    Expanded(child: _HeroImage(context)),
                  ],
                ),
        ),
      ),
    );
  }

  Widget _HeroContent(BuildContext context, {bool isSmallScreen = false}) {
    return Column(
      crossAxisAlignment: isSmallScreen ? CrossAxisAlignment.center : CrossAxisAlignment.start,
      children: [
        Text(
          'Your Home,\nSpotlessly Clean',
          style: TextStyle(
            fontSize: isSmallScreen ? 36 : 56,
            fontWeight: FontWeight.bold,
            height: 1.2,
            color: const Color(0xFF1F2937),
          ),
          textAlign: isSmallScreen ? TextAlign.center : TextAlign.start,
        ),
        const SizedBox(height: 24),
        Text(
          'Connect with trusted professional cleaners in your area. Book instantly or schedule for later.',
          style: TextStyle(
            fontSize: isSmallScreen ? 16 : 20,
            color: const Color(0xFF6B7280),
            height: 1.5,
          ),
          textAlign: isSmallScreen ? TextAlign.center : TextAlign.start,
        ),
        const SizedBox(height: 40),
        Wrap(
          spacing: 16,
          runSpacing: 16,
          alignment: isSmallScreen ? WrapAlignment.center : WrapAlignment.start,
          children: [
            Container(
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF14B8A6), Color(0xFF06B6D4)],
                ),
                borderRadius: BorderRadius.circular(12),
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF14B8A6).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: ElevatedButton(
                onPressed: () => context.go('/auth/register'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.transparent,
                  shadowColor: Colors.transparent,
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmallScreen ? 32 : 48,
                    vertical: isSmallScreen ? 16 : 20,
                  ),
                ),
                child: Text(
                  'Get Started',
                  style: TextStyle(fontSize: isSmallScreen ? 16 : 18),
                ),
              ),
            ),
            OutlinedButton(
              onPressed: () {},
              style: OutlinedButton.styleFrom(
                side: const BorderSide(color: Color(0xFF14B8A6), width: 2),
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 32 : 48,
                  vertical: isSmallScreen ? 16 : 20,
                ),
              ),
              child: Text(
                'Learn More',
                style: TextStyle(fontSize: isSmallScreen ? 16 : 18),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _HeroImage(BuildContext context) {
    return Container(
      height: 400,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: const LinearGradient(
          colors: [Color(0xFF14B8A6), Color(0xFF06B6D4)],
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF14B8A6).withOpacity(0.3),
            blurRadius: 40,
            offset: const Offset(0, 20),
          ),
        ],
      ),
      child: const Center(
        child: Icon(
          Icons.cleaning_services,
          size: 200,
          color: Colors.white,
        ),
      ),
    );
  }

  Widget _FeaturesSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              Text(
                'Why Choose clirnar?',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'The easiest way to find trusted cleaning professionals',
                style: TextStyle(
                  fontSize: 18,
                  color: Colors.grey[600],
                ),
              ),
              const SizedBox(height: 60),
              Wrap(
                spacing: 40,
                runSpacing: 40,
                children: [
                  _FeatureCard(
                    icon: Icons.search,
                    title: 'Easy Booking',
                    description: 'Find and book cleaners in just a few taps',
                  ),
                  _FeatureCard(
                    icon: Icons.verified_user,
                    title: 'Trusted Professionals',
                    description: 'All cleaners are verified and rated',
                  ),
                  _FeatureCard(
                    icon: Icons.schedule,
                    title: 'Flexible Scheduling',
                    description: 'Book instantly or schedule for later',
                  ),
                  _FeatureCard(
                    icon: Icons.payment,
                    title: 'Secure Payment',
                    description: 'Safe and encrypted payment processing',
                  ),
                  _FeatureCard(
                    icon: Icons.star,
                    title: 'Quality Guaranteed',
                    description: 'Read reviews from verified customers',
                  ),
                  _FeatureCard(
                    icon: Icons.support_agent,
                    title: '24/7 Support',
                    description: 'We are here to help anytime',
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _HowItWorksSection() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 60),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1200),
          child: Column(
            children: [
              const Text(
                'How It Works',
                style: TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF1F2937),
                ),
              ),
              const SizedBox(height: 60),
              LayoutBuilder(
                builder: (context, constraints) {
                  if (constraints.maxWidth < 900) {
                    // Stack vertically on small screens
                    return Column(
                      children: [
                        _StepCard(
                          number: '1',
                          title: 'Post Your Job',
                          description: 'Describe your cleaning needs and preferences',
                        ),
                        const SizedBox(height: 24),
                        _StepCard(
                          number: '2',
                          title: 'Get Matched',
                          description: 'Nearby cleaners receive your request',
                        ),
                        const SizedBox(height: 24),
                        _StepCard(
                          number: '3',
                          title: 'Enjoy Clean Home',
                          description: 'Sit back while we make your space shine',
                        ),
                      ],
                    );
                  } else {
                    // Display horizontally on larger screens
                    return IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(
                            child: _StepCard(
                              number: '1',
                              title: 'Post Your Job',
                              description: 'Describe your cleaning needs and preferences',
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: _StepCard(
                              number: '2',
                              title: 'Get Matched',
                              description: 'Nearby cleaners receive your request',
                            ),
                          ),
                          const SizedBox(width: 24),
                          Expanded(
                            child: _StepCard(
                              number: '3',
                              title: 'Enjoy Clean Home',
                              description: 'Sit back while we make your space shine',
                            ),
                          ),
                        ],
                      ),
                    );
                  }
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _CTASection(BuildContext context) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 40 : 80),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF14B8A6), Color(0xFF06B6D4)],
        ),
      ),
      child: Center(
        child: Column(
          children: [
            Text(
              'Ready to Get Started?',
              style: TextStyle(
                fontSize: isSmallScreen ? 28 : 40,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            Text(
              'Join thousands of satisfied customers',
              style: TextStyle(
                fontSize: isSmallScreen ? 16 : 18,
                color: Colors.white.withOpacity(0.9),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 40),
            ElevatedButton(
              onPressed: () => context.go('/auth/register'),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor: const Color(0xFF14B8A6),
                padding: EdgeInsets.symmetric(
                  horizontal: isSmallScreen ? 40 : 60,
                  vertical: isSmallScreen ? 16 : 24,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
                elevation: 8,
              ),
              child: Text(
                'Sign Up Now',
                style: TextStyle(
                  fontSize: isSmallScreen ? 16 : 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _Footer() {
    return Container(
      padding: const EdgeInsets.all(40),
      color: Colors.grey[900],
      child: Center(
        child: Column(
          children: [
            Text(
              'clirnar',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 16),
            Text(
              '© 2024 clirnar. All rights reserved.',
              style: TextStyle(color: Colors.grey[400]),
            ),
          ],
        ),
      ),
    );
  }
}

class _FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const _FeatureCard({
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 300,
      child: Card(
        elevation: 4,
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(
                  icon,
                  size: 48,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              const SizedBox(height: 24),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              Text(
                description,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StepCard extends StatelessWidget {
  final String number;
  final String title;
  final String description;

  const _StepCard({
    required this.number,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Container(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 80,
              height: 80,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF14B8A6), Color(0xFF06B6D4)],
                ),
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: const Color(0xFF14B8A6).withOpacity(0.3),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Center(
                child: Text(
                  number,
                  style: const TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),
            Text(
              title,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF1F2937),
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 12),
            Text(
              description,
              style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF6B7280),
                height: 1.5,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

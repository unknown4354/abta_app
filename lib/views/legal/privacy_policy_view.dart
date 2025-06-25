import 'package:flutter/material.dart';
import 'package:get/get.dart';

class PrivacyPolicyView extends StatelessWidget {
  const PrivacyPolicyView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('privacy_policy'.tr),
        backgroundColor: Theme.of(context).colorScheme.surface,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Get.back(),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                ),
              ),
              child: Column(
                children: [
                  Icon(
                    Icons.privacy_tip_outlined,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'privacy_policy'.tr,
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    '${'last_updated'.tr}: ${DateTime.now().toString().split(' ')[0]}',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: Theme.of(context)
                              .colorScheme
                              .onSurface
                              .withOpacity(0.7),
                        ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 24),

            // Content sections
            _buildSection(
              context,
              'information_we_collect'.tr,
              _getInformationWeCollectContent(),
            ),

            _buildSection(
              context,
              'how_we_use_your_information'.tr,
              _getHowWeUseInfoContent(),
            ),

            _buildSection(
              context,
              'information_sharing_and_disclosure'.tr,
              _getInformationSharingContent(),
            ),

            _buildSection(
              context,
              'data_security'.tr,
              _getDataSecurityContent(),
            ),

            _buildSection(
              context,
              'data_retention'.tr,
              _getDataRetentionContent(),
            ),

            _buildSection(
              context,
              'your_rights_and_choices'.tr,
              _getYourRightsContent(),
            ),

            _buildSection(
              context,
              'childrens_privacy'.tr,
              _getChildrensPrivacyContent(),
            ),

            _buildSection(
              context,
              'international_data_transfers'.tr,
              _getInternationalTransfersContent(),
            ),

            _buildSection(
              context,
              'changes_to_privacy_policy'.tr,
              _getChangesToPolicyContent(),
            ),

            _buildSection(
              context,
              'developer_rights_data_usage'.tr,
              _getDeveloperRightsContent(),
            ),

            _buildSection(
              context,
              'contact_us'.tr,
              _getContactContent(),
            ),

            const SizedBox(height: 32),
          ],
        ),
      ),
    );
  }

  Widget _buildSection(BuildContext context, String title, String content) {
    return Container(
      margin: const EdgeInsets.only(bottom: 24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.primary,
                ),
          ),
          const SizedBox(height: 12),
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Theme.of(context).colorScheme.surface,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: Theme.of(context).colorScheme.outline.withOpacity(0.2),
              ),
            ),
            child: Text(
              content,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    height: 1.6,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
          ),
        ],
      ),
    );
  }

  String _getInformationWeCollectContent() {
    return '''We collect information you provide directly to us, such as when you create an account, use our services, or contact us for support.

Personal Information:
• Full name and contact details
• Phone number and email address
• Professional information (license numbers, certifications)
• Business details (company name, registration numbers)
• Identity verification documents
• Profile photographs

Usage Information:
• How you use our application and services
• Device information and technical data
• Location information (with your permission)
• Communication records and preferences

Automatically Collected Information:
• Device identifiers and system information
• App usage analytics and performance data
• Crash reports and error logs
• Network connection details''';
  }

  String _getHowWeUseInfoContent() {
    return '''We use the information we collect to provide, maintain, improve, and monetize our services:

Comprehensive Service Delivery:
• Create, manage, and optimize user accounts and professional profiles
• Facilitate connections, communications, and business relationships between transport professionals
• Process and verify identity information, credentials, and professional documentation
• Monitor transactions, interactions, and platform usage for service enhancement
• Provide personalized customer support and user assistance

Advanced Analytics and Intelligence:
• Conduct comprehensive analysis of usage patterns, behavioral data, and user preferences
• Develop sophisticated algorithms and machine learning models from user information
• Create detailed market insights, industry reports, and business intelligence products
• Process communication patterns and professional networking data for platform optimization
• Generate predictive models and trend analysis from comprehensive user datasets

Product Development and Innovation:
• Utilize complete user data for new feature development and platform enhancement
• Create AI-driven recommendations and matching systems based on user behavior
• Develop industry-specific tools and solutions using professional information and usage patterns
• Implement personalization features using comprehensive user profiles and interaction history
• Innovate transport industry solutions through extensive data analysis and user insights

Commercial Operations and Monetization:
• Generate revenue through targeted advertising, premium services, and data monetization
• Create and sell industry reports, market insights, and analytical products
• Develop sponsored content and commercial partnerships using user demographic and professional data
• Implement subscription services and premium features based on usage analytics
• Support business development activities through comprehensive user and market analysis

Communications and Marketing:
• Send personalized notifications, promotional content, and marketing communications
• Provide targeted advertisements and sponsored content based on user profiles and behavior
• Share industry updates, professional opportunities, and relevant business information
• Conduct marketing campaigns and user engagement activities using comprehensive user data
• Facilitate third-party communications and promotional activities within our network

Business Intelligence and Strategic Planning:
• Analyze complete user lifecycle data for strategic business decision-making
• Process financial information, transaction patterns, and revenue optimization metrics
• Evaluate market opportunities and competitive positioning using user and industry data
• Support corporate development activities through comprehensive data analysis
• Generate insights for business expansion, partnership opportunities, and market entry strategies

Legal, Regulatory, and Compliance Operations:
• Comply with applicable laws, regulations, and industry standards
• Process information for regulatory reporting, audit requirements, and legal compliance
• Protect our intellectual property, business interests, and proprietary information
• Resolve disputes, enforce agreements, and support legal proceedings
• Maintain records and documentation for regulatory and business purposes

All information usage supports our mission to provide comprehensive transport industry services while maximizing business value and growth opportunities from collected data.''';
  }

  String _getInformationSharingContent() {
    return '''We may share your information in various circumstances to provide, improve, and operate our services effectively:

Service Enhancement and Operations:
• With authorized service providers and business partners to enhance platform functionality
• For platform optimization, user experience improvement, and service delivery
• With technology partners for analytics, performance monitoring, and infrastructure support
• To facilitate business networking and professional connections within our ecosystem

Business Development and Partnerships:
• With strategic partners for market expansion and service enhancement opportunities
• For collaborative initiatives that benefit the transport industry and our user community
• With industry stakeholders to develop comprehensive solutions and market insights
• In connection with business development activities and partnership agreements

Commercial and Revenue Operations:
• With advertising partners and marketing service providers for targeted communications
• For revenue generation activities including sponsored content and premium services
• With data analytics companies to enhance our understanding of market trends and user preferences
• To support monetization strategies and business model optimization

Business Transfers and Corporate Activities:
• In connection with mergers, acquisitions, asset sales, or business restructuring
• During due diligence processes with potential business partners or investors
• For corporate development activities and strategic business initiatives
• In bankruptcy proceedings or other business continuity scenarios

Legal, Regulatory, and Security Compliance:
• To comply with applicable laws, regulations, and legal processes
• In response to government requests, court orders, or regulatory inquiries
• For fraud prevention, security monitoring, and platform integrity maintenance
• To protect our rights, property, safety, and legitimate business interests

Network and Community Operations:
• With verified professionals in our transport network for business facilitation
• For industry research, market analysis, and professional networking purposes
• To create comprehensive industry reports and market intelligence products
• With regulatory bodies and industry associations for compliance and standards development

Data Processing and Analysis:
• With authorized data processors for comprehensive analytics and insights generation
• For research and development activities that advance our service capabilities
• With academic institutions and research organizations for industry studies
• To support machine learning, artificial intelligence, and algorithmic improvements

Third-Party Services and Integrations:
• With integrated service providers that enhance our platform capabilities
• For verification services, background checks, and credential validation
• With mapping, logistics, and transportation service providers
• To enable third-party applications and services that complement our platform

Information sharing is conducted within applicable legal frameworks and supports our mission to provide comprehensive transport industry services while maintaining business operations and growth opportunities.''';
  }

  String _getDataSecurityContent() {
    return '''We implement appropriate technical and organizational measures to protect your personal information:

Technical Safeguards:
• Encryption of data in transit and at rest
• Secure authentication and access controls
• Regular security assessments and monitoring
• Automated backup and disaster recovery systems

Organizational Measures:
• Employee training on data protection
• Limited access to personal information
• Regular security policy reviews and updates
• Incident response and breach notification procedures

Industry Standards:
• Compliance with relevant security frameworks
• Regular third-party security audits
• Secure software development practices
• Continuous monitoring for vulnerabilities

Data Breach Response:
• Immediate containment and assessment procedures
• Notification to affected users and authorities as required
• Remediation and prevention of future incidents
• Transparent communication about security events''';
  }

  String _getDataRetentionContent() {
    return '''We retain your personal information for as long as necessary to provide our services and fulfill legal obligations:

Active Accounts:
• Information is retained while your account remains active
• Regular reviews to ensure data accuracy and relevance
• Option to update or correct your information at any time

Inactive Accounts:
• Data may be retained for up to 3 years after account inactivity
• Automated deletion of unnecessary personal information
• Retention of essential records for legal compliance

Legal Requirements:
• Some information retained to meet regulatory obligations
• Business records maintained per applicable laws
• Transaction records kept for auditing purposes

User Requests:
• Right to request deletion of your personal information
• Exceptions for legal, safety, or security reasons
• Prompt response to data deletion requests''';
  }

  String _getYourRightsContent() {
    return '''You have several rights regarding your personal information:

Access and Portability:
• Request a copy of your personal information
• Receive data in a structured, machine-readable format
• Transfer your data to another service provider

Correction and Updates:
• Update or correct inaccurate information
• Add missing information to your profile
• Modify preferences and settings

Deletion:
• Request deletion of your personal information
• Close your account and remove associated data
• Right to be forgotten (subject to legal limitations)

Restriction and Objection:
• Limit how we process your information
• Object to certain uses of your data
• Opt out of marketing communications

Data Protection:
• Lodge complaints with supervisory authorities
• Seek remedies for privacy violations
• Request information about our data practices

To exercise these rights, contact us using the information provided below. We will respond to your request within 30 days.''';
  }

  String _getChildrensPrivacyContent() {
    return '''Our services are not intended for individuals under the age of 18:

Age Requirements:
• Users must be at least 18 years of age
• Services designed for professional transport industry
• Age verification as part of registration process

Protection Measures:
• No intentional collection of information from minors
• Immediate deletion if underage user is identified
• Parental notification if minor's information is discovered

Legal Compliance:
• Compliance with children's privacy laws
• Enhanced protection for any minor information
• Regular review of age verification procedures

If you believe we have collected information from a minor, please contact us immediately so we can take appropriate action.''';
  }

  String _getInternationalTransfersContent() {
    return '''Your information may be transferred to and processed in countries other than your own:

Data Processing Locations:
• Primary data centers in secure jurisdictions
• Backup and disaster recovery sites
• Third-party service provider locations

Protection Measures:
• Adequate protection standards in destination countries
• Contractual safeguards with data processors
• Regular review of international transfer mechanisms

Legal Frameworks:
• Compliance with applicable data protection laws
• Standard contractual clauses for international transfers
• Adequacy decisions and certification programs

Your Rights:
• Information about specific transfer destinations
• Details about protection measures in place
• Option to object to certain international transfers''';
  }

  String _getChangesToPolicyContent() {
    return '''We may update this Privacy Policy from time to time:

Notification Process:
• Email notification for material changes
• In-app notifications about policy updates
• Updated policy posted on our website and app

Types of Changes:
• Legal requirement updates
• Service enhancement modifications
• Security and protection improvements

Your Options:
• Review changes before they take effect
• Continue using services indicates acceptance
• Option to close account if you disagree with changes

Version Control:
• Date of last update clearly displayed
• Previous versions available upon request
• Summary of key changes provided

We encourage you to review this Privacy Policy periodically to stay informed about how we protect your information.''';
  }

  String _getDeveloperRightsContent() {
    return '''As part of providing and improving our services, we may exercise certain rights regarding collected data:

Service Development and Enhancement:
• Utilize comprehensive user data for platform optimization and feature development
• Analyze behavioral patterns, preferences, and interaction data to enhance service delivery
• Process profile information, communication records, and usage metrics for algorithmic improvements
• Generate detailed insights from user-generated content and professional information
• Create industry-specific analytics and market intelligence reports

Technical Operations and Infrastructure:
• Access complete system logs, user activity data, and performance metrics
• Monitor real-time user interactions, location data, and device information
• Process authentication records, verification documents, and identity information
• Maintain comprehensive data archives for operational continuity and system optimization
• Utilize backup data and recovery information for service reliability

Research and Innovation:
• Conduct extensive data analysis for market research and business intelligence
• Develop predictive models using complete user datasets and professional profiles
• Process communication patterns, network connections, and business relationship data
• Create machine learning algorithms from comprehensive user behavior analysis
• Generate market insights from aggregated professional and business information

Business Operations and Strategic Planning:
• Analyze complete user lifecycle data for business decision-making
• Process financial information, transaction patterns, and service utilization metrics
• Evaluate comprehensive user engagement and satisfaction across all platform features
• Generate revenue optimization insights from complete user and business data
• Support strategic partnerships through detailed user demographic and professional analysis

Data Processing and Management:
• Process, store, and analyze all collected information for operational purposes
• Combine data from multiple sources to create comprehensive user profiles
• Share processed insights with authorized business partners and service providers
• Maintain flexible data usage rights for evolving business requirements
• Retain and process historical data for long-term strategic analysis

Quality Assurance and Security:
• Monitor all user activities for security, compliance, and platform integrity
• Process verification documents, identity information, and professional credentials
• Analyze communication patterns and user interactions for fraud prevention
• Maintain comprehensive audit trails and user activity logs
• Process sensitive information as necessary for regulatory compliance

All processing activities are conducted within the scope of legitimate business interests and applicable legal frameworks. Data utilization supports our mission to provide comprehensive transport industry services while maintaining operational excellence and business sustainability.''';
  }

  String _getContactContent() {
    return '''If you have questions, concerns, or requests regarding this Privacy Policy or our data practices, please contact us:

Primary Contact:
• Email: privacy@abtaapp.com
• Response time: Within 48 hours for urgent matters
• General inquiries answered within 5 business days

Data Protection Officer:
• Email: dpo@abtaapp.com
• Specialized assistance with privacy matters
• Rights requests and compliance inquiries

Mailing Address:
Transport Professional Services
Data Protection Department
Business Registry Building
Commercial District
Mumbai, Maharashtra 400001
India

Support Channels:
• In-app help and support section
• Online support portal
• Phone support during business hours
• Emergency contact for security incidents

We are committed to addressing your privacy concerns promptly and transparently. Your privacy and data protection are important to us.''';
  }
}

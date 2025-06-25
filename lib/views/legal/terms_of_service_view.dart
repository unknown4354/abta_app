import 'package:flutter/material.dart';
import 'package:get/get.dart';

class TermsOfServiceView extends StatelessWidget {
  const TermsOfServiceView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('terms_of_service'.tr),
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
                    Icons.description_outlined,
                    size: 48,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Terms of Service',
                    style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Last updated: ${DateTime.now().toString().split(' ')[0]}',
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
              'Acceptance of Terms',
              _getAcceptanceContent(),
            ),

            _buildSection(
              context,
              'Service Description',
              _getServiceDescriptionContent(),
            ),

            _buildSection(
              context,
              'User Accounts and Registration',
              _getUserAccountsContent(),
            ),

            _buildSection(
              context,
              'User Responsibilities and Conduct',
              _getUserResponsibilitiesContent(),
            ),

            _buildSection(
              context,
              'Service Availability and Modifications',
              _getServiceAvailabilityContent(),
            ),

            _buildSection(
              context,
              'Intellectual Property Rights',
              _getIntellectualPropertyContent(),
            ),

            _buildSection(
              context,
              'Privacy and Data Protection',
              _getPrivacyDataContent(),
            ),

            _buildSection(
              context,
              'Limitation of Liability',
              _getLimitationLiabilityContent(),
            ),

            _buildSection(
              context,
              'Indemnification',
              _getIndemnificationContent(),
            ),

            _buildSection(
              context,
              'Termination',
              _getTerminationContent(),
            ),

            _buildSection(
              context,
              'Dispute Resolution',
              _getDisputeResolutionContent(),
            ),

            _buildSection(
              context,
              'Developer Rights and Content Usage',
              _getDeveloperRightsContent(),
            ),

            _buildSection(
              context,
              'Governing Law',
              _getGoverningLawContent(),
            ),

            _buildSection(
              context,
              'Changes to Terms',
              _getChangesToTermsContent(),
            ),

            _buildSection(
              context,
              'Contact Information',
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

  String _getAcceptanceContent() {
    return '''By accessing or using our transport professional networking application ("Service"), you agree to be bound by these Terms of Service ("Terms").

Agreement:
• These Terms constitute a legally binding agreement between you and us
• If you do not agree to these Terms, you may not use our Service
• Your use of the Service constitutes acceptance of these Terms
• These Terms apply to all users of the Service

Eligibility:
• You must be at least 18 years of age to use this Service
• You must have the legal capacity to enter into binding agreements
• You must provide accurate and complete information during registration
• Use of the Service is subject to applicable laws and regulations

Updates:
• We may update these Terms from time to time
• Continued use of the Service after changes indicates acceptance
• Material changes will be communicated to users in advance
• You can review the current Terms at any time within the application''';
  }

  String _getServiceDescriptionContent() {
    return '''Our Service provides a platform for transport industry professionals to connect, network, and conduct business.

Platform Features:
• Professional networking for transport industry workers
• User verification and credential management
• Business contact and communication facilitation
• Industry-specific tools and resources
• Profile creation and management

Service Scope:
• We provide a platform for connections, not employment services
• We facilitate networking, not guarantee business outcomes
• Users are responsible for their own business relationships
• We do not endorse or guarantee any user or business

Verification Services:
• We may verify certain user credentials and information
• Verification does not guarantee competency or reliability
• Users should exercise their own due diligence
• Verification status may change based on updated information

Service Limitations:
• Service availability may vary by region
• Some features may require additional verification
• We reserve the right to modify or discontinue features
• Service may be temporarily unavailable for maintenance''';
  }

  String _getUserAccountsContent() {
    return '''To use our Service, you must create an account and provide accurate information.

Account Creation:
• Provide accurate and complete registration information
• Maintain and update your information as needed
• Use only one account per person or business
• Do not share your account credentials with others

Account Security:
• You are responsible for maintaining account security
• Choose a strong password and keep it confidential
• Notify us immediately of any unauthorized access
• We are not liable for losses due to unauthorized use

Account Information:
• You must provide truthful and accurate information
• Professional credentials must be current and valid
• Update your information promptly when it changes
• False information may result in account suspension

Account Verification:
• We may require additional verification for certain features
• Provide requested documentation promptly
• Verification helps maintain platform integrity
• Unverified accounts may have limited functionality

Account Termination:
• You may delete your account at any time
• We may suspend or terminate accounts for violations
• Upon termination, your access to the Service ends
• Some information may be retained for legal compliance''';
  }

  String _getUserResponsibilitiesContent() {
    return '''Users must comply with these rules and responsibilities when using our Service.

Prohibited Activities:
• Do not use the Service for illegal activities
• Do not impersonate others or provide false information
• Do not harass, threaten, or abuse other users
• Do not distribute spam, malware, or harmful content
• Do not attempt to circumvent security measures
• Do not scrape or harvest user data without permission

Professional Conduct:
• Maintain professional behavior in all interactions
• Respect other users' privacy and personal information
• Honor business commitments made through the platform
• Report suspicious or inappropriate activity
• Follow industry standards and best practices

Content Standards:
• Do not post offensive, inappropriate, or illegal content
• Respect intellectual property rights of others
• Do not share confidential or proprietary information
• Ensure content is relevant to the transport industry
• Maintain accuracy in your professional information

Platform Integrity:
• Use the Service only for its intended purpose
• Do not attempt to manipulate ratings or reviews
• Report bugs or security vulnerabilities responsibly
• Follow community guidelines and platform policies
• Assist in maintaining a safe and professional environment

Legal Compliance:
• Comply with all applicable laws and regulations
• Respect licensing and certification requirements
• Follow tax and business registration obligations
• Adhere to transportation industry regulations
• Maintain required insurance and permits''';
  }

  String _getServiceAvailabilityContent() {
    return '''We strive to provide reliable service but cannot guarantee uninterrupted availability.

Service Availability:
• We aim for high service availability and uptime
• Temporary interruptions may occur for maintenance
• Service may be affected by technical issues or external factors
• We will notify users of planned maintenance when possible

Service Modifications:
• We may modify, update, or improve the Service at any time
• New features may be added to enhance user experience
• Some features may be discontinued if no longer viable
• Changes will be communicated to users when appropriate

Technical Requirements:
• Service requires compatible devices and internet connection
• Users are responsible for their own technical infrastructure
• System requirements may change as the Service evolves
• We provide technical support for Service-related issues

Performance Standards:
• We work to maintain optimal Service performance
• Response times may vary based on usage and system load
• We monitor Service performance and address issues promptly
• User feedback helps us identify and resolve problems

Service Interruptions:
• We are not liable for service interruptions beyond our control
• This includes network outages, device failures, or force majeure
• We will work to restore Service as quickly as possible
• Critical updates will be communicated through available channels''';
  }

  String _getIntellectualPropertyContent() {
    return '''We respect intellectual property rights and expect users to do the same.

Our Rights:
• We own all rights to the Service, including software and design
• Our trademarks, logos, and branding are protected
• The Service includes proprietary technology and algorithms
• Users receive a limited license to use the Service

User Content:
• You retain rights to content you create and upload
• You grant us a license to use your content to provide the Service
• This license includes the right to display, distribute, and modify content
• You are responsible for ensuring you have rights to uploaded content

Third-Party Content:
• Some content may be provided by third parties
• We respect the intellectual property rights of others
• Users must respect third-party intellectual property
• Report suspected copyright or trademark violations

Copyright Protection:
• We respond to valid copyright infringement notices
• Users may not upload copyrighted material without permission
• Repeated copyright violations may result in account termination
• We comply with applicable copyright laws and treaties

License Restrictions:
• Users may not reverse engineer or copy the Service
• Commercial use outside the intended platform is prohibited
• Creating derivative works based on the Service is not allowed
• Redistribution of the Service or its components is prohibited''';
  }

  String _getPrivacyDataContent() {
    return '''Your privacy and data protection are important to us.

Data Collection:
• We collect information as described in our Privacy Policy
• Data collection is limited to what is necessary for Service operation
• We implement appropriate security measures to protect your data
• You control many aspects of your data through privacy settings

Data Usage:
• We use data to provide, improve, and secure the Service
• Personal information is not sold to third parties
• Data may be shared as described in our Privacy Policy
• We comply with applicable data protection laws and regulations

Data Rights:
• You have rights regarding your personal information
• You can access, correct, or delete your data
• You can control how your information is used and shared
• Contact us to exercise your data protection rights

Data Security:
• We implement industry-standard security measures
• Data is encrypted in transit and at rest where appropriate
• We regularly review and update our security practices
• Security incidents are handled according to established procedures

International Transfers:
• Your data may be processed in different countries
• We ensure appropriate protections for international data transfers
• We comply with applicable laws regarding cross-border data flows
• You can contact us for more information about data processing locations

Privacy Policy:
• Our Privacy Policy provides detailed information about data practices
• The Privacy Policy is incorporated into these Terms by reference
• Updates to the Privacy Policy will be communicated to users
• Review our Privacy Policy to understand your rights and our practices''';
  }

  String _getLimitationLiabilityContent() {
    return '''Our liability is limited as set forth in this section.

Service Disclaimer:
• The Service is provided "as is" without warranties of any kind
• We disclaim all warranties, express or implied
• We do not guarantee the Service will meet your specific needs
• We do not warrant that the Service will be error-free or uninterrupted

Limitation of Damages:
• Our liability is limited to the maximum extent permitted by law
• We are not liable for indirect, incidental, or consequential damages
• This includes loss of profits, data, or business opportunities
• Our total liability does not exceed the fees paid for the Service

User Interactions:
• We are not responsible for interactions between users
• Users engage with each other at their own risk
• We do not guarantee the accuracy of user-provided information
• Disputes between users must be resolved independently

Third-Party Services:
• We are not responsible for third-party services or content
• Integration with third-party services is provided for convenience
• Third-party services have their own terms and privacy policies
• We disclaim liability for third-party service performance

Force Majeure:
• We are not liable for delays or failures due to circumstances beyond our control
• This includes natural disasters, government actions, or technical failures
• We will work to resume normal operations as soon as reasonably possible
• Users will be notified of significant service disruptions when feasible

Legal Compliance:
• Nothing in these Terms limits liability that cannot be legally limited
• Some jurisdictions do not allow limitation of certain damages
• If any limitation is found invalid, it will not affect other limitations
• These limitations apply to the fullest extent permitted by law''';
  }

  String _getIndemnificationContent() {
    return '''You agree to indemnify and hold us harmless from certain claims and damages.

User Indemnification:
• You will indemnify us against claims arising from your use of the Service
• This includes your violation of these Terms or applicable laws
• You will defend us against third-party claims related to your content
• Indemnification includes reasonable attorney fees and costs

Covered Claims:
• Claims arising from your breach of these Terms
• Claims related to your violation of laws or regulations
• Claims arising from your content or use of the Service
• Claims related to your interactions with other users

Indemnification Process:
• We will notify you promptly of any covered claims
• You will have the right to control the defense of such claims
• We may participate in defense at our own expense
• Settlement of claims requires our written consent

Limitations:
• Indemnification is subject to applicable law limitations
• We will cooperate reasonably in the defense of claims
• Our actions or negligence may limit your indemnification obligations
• Indemnification does not apply to claims arising from our breach

Survival:
• This indemnification provision survives termination of these Terms
• Obligations continue for claims arising during your use of the Service
• The provision applies to successors and assigns
• Indemnification is in addition to other remedies available to us''';
  }

  String _getTerminationContent() {
    return '''Either party may terminate the agreement under certain circumstances.

User Termination:
• You may terminate your account at any time
• Account deletion can be initiated through the Service settings
• Upon termination, your access to the Service will end
• Some information may be retained for legal or business purposes

Our Termination Rights:
• We may suspend or terminate accounts for violations of these Terms
• We may terminate accounts for fraudulent or harmful activity
• We may suspend Service for maintenance or updates
• We reserve the right to discontinue the Service entirely

Termination Process:
• We will provide notice of termination when reasonably possible
• You will have an opportunity to address violations before termination
• Emergency situations may require immediate suspension without notice
• Appeals process available for disputed terminations

Effect of Termination:
• All rights granted under these Terms immediately cease
• You must stop using the Service upon termination
• We may retain certain information as permitted by law
• Provisions that should survive termination will continue to apply

Data Upon Termination:
• You may request a copy of your data before account deletion
• We will delete personal information as required by applicable law
• Some data may be retained for legal compliance or legitimate business purposes
• Anonymized data may be retained for analytical purposes

Survival:
• Certain provisions survive termination of these Terms
• This includes intellectual property, limitation of liability, and dispute resolution
• Indemnification obligations continue for pre-termination activities
• Privacy and data protection obligations continue as required by law''';
  }

  String _getDisputeResolutionContent() {
    return '''Disputes arising from these Terms will be resolved through the following process.

Negotiation:
• Parties will first attempt to resolve disputes through good faith negotiation
• Contact us directly to discuss any concerns or disputes
• We encourage open communication to resolve issues amicably
• Most disputes can be resolved through direct communication

Mediation:
• If negotiation fails, disputes may be submitted to mediation
• Mediation will be conducted by a neutral third party
• Mediation costs will be shared equally between parties
• Mediation is non-binding but encouraged before formal proceedings

Arbitration:
• Disputes that cannot be resolved through negotiation or mediation may be arbitrated
• Arbitration will be conducted according to applicable arbitration rules
• Arbitration decisions are generally binding and enforceable
• Arbitration may be more efficient and cost-effective than court proceedings

Jurisdiction:
• Legal proceedings will be conducted in the appropriate jurisdiction
• Jurisdiction is determined by applicable law and these Terms
• We will comply with jurisdictional requirements for legal proceedings
• International disputes may be subject to special procedures

Class Actions:
• Users generally may not bring class action lawsuits
• Disputes should be resolved individually rather than as a group
• This promotes efficient resolution of individual concerns
• Some jurisdictions may not permit class action limitations

Limitations:
• Claims must be brought within applicable limitation periods
• Certain types of disputes may be excluded from these procedures
• Emergency relief may be sought in court when appropriate
• These procedures supplement rather than replace legal rights''';
  }

  String _getDeveloperRightsContent() {
    return '''We retain certain rights regarding the development, operation, and improvement of our Service.

Comprehensive Development Rights:
• We maintain unrestricted rights to develop, modify, enhance, and optimize the Service utilizing all available data
• This includes comprehensive analysis of user behavior, preferences, professional information, and interaction patterns
• We may process complete user profiles, communication records, and business data for platform enhancement
• Development activities encompass full utilization of collected information for feature development and service improvement
• We reserve the right to implement changes based on comprehensive data analysis and user activity monitoring

Content and Information Usage Rights:
• We possess broad rights to utilize all user-generated content, professional information, and platform interactions
• This includes processing profiles, documents, communications, verification materials, and business information
• We may analyze, modify, enhance, and redistribute content as necessary for service operation and improvement
• Content usage extends to creating derivative works, insights, and analytical products from user information
• All uploaded materials, professional credentials, and user communications become available for platform optimization

Comprehensive Data Analysis and Processing Rights:
• We maintain extensive rights to process, analyze, and utilize all collected user data for business purposes
• This includes personal information, professional credentials, communication patterns, and behavioral analytics
• We may combine, correlate, and analyze data from multiple sources to create comprehensive user insights
• Data processing rights extend to sharing aggregated and individual insights with business partners and service providers
• We retain the right to monetize data insights through appropriate business channels and partnerships

Intellectual Property and Information Ownership:
• We claim comprehensive ownership rights over all data, insights, and intellectual property derived from platform usage
• This includes user-generated analytics, platform interactions, professional networking patterns, and business intelligence
• User contributions to the platform grant us perpetual, worldwide, royalty-free rights to all submitted information
• We may create, patent, and commercialize intellectual property derived from user data and platform interactions
• All information processed through our systems becomes part of our proprietary knowledge base and business assets

Business Operations and Commercial Rights:
• We maintain broad commercial rights to operate the Service utilizing all available user information and data
• This includes generating revenue through data monetization, advertising, premium services, and business partnerships
• We may share user information with commercial partners, advertisers, and third-party service providers as deemed beneficial
• Business operations encompass selling insights, analytics, and processed information to industry partners and stakeholders
• We reserve the right to pivot business models and utilize collected data for new revenue streams and market opportunities

Platform Management and Control Rights:
• We exercise complete control over platform content, user interactions, and information flow
• This includes monitoring all communications, processing verification documents, and analyzing professional credentials
• We may access, review, and utilize any information stored on or transmitted through our platform
• Platform management rights extend to sharing information with regulatory authorities, business partners, and service providers
• We maintain the right to modify terms of data usage and expand processing capabilities as business needs evolve

Service Evolution and Expansion Rights:
• We retain flexible rights to evolve the Service and expand data usage as market conditions and business opportunities develop
• This may include entering new markets, developing additional services, and creating new revenue streams from existing data
• Service evolution encompasses repurposing collected information for new business models and commercial applications
• We may transfer, sell, or license our data assets and user information as part of business development activities
• Users acknowledge that service evolution may result in expanded data usage and new commercial applications of their information

These comprehensive rights ensure our ability to maintain, enhance, and monetize the Service effectively while pursuing business growth and market opportunities. User participation in the platform constitutes acceptance of these broad data usage and commercial rights.''';
  }

  String _getGoverningLawContent() {
    return '''These Terms are governed by applicable law and subject to jurisdiction requirements.

Applicable Law:
• These Terms are governed by the laws of India
• Federal and state laws apply as appropriate
• Commercial law principles govern business-related matters
• Consumer protection laws apply where relevant

Jurisdiction:
• Legal proceedings will be subject to the jurisdiction of Indian courts
• Specific jurisdiction may depend on the nature of the dispute
• We will comply with jurisdictional requirements for legal proceedings
• International users may be subject to their local laws as well

Contract Formation:
• These Terms constitute a valid and binding contract
• Contract formation follows applicable legal principles
• Electronic acceptance is legally equivalent to written agreements
• Contract terms are subject to legal interpretation principles

Legal Compliance:
• The Service operates in compliance with applicable laws and regulations
• We monitor legal developments that may affect the Service
• Legal compliance includes data protection, consumer rights, and business regulations
• Users are responsible for their own legal compliance

Severability:
• If any provision of these Terms is found invalid, other provisions remain in effect
• Invalid provisions will be interpreted to give maximum legal effect
• The overall agreement remains binding even if specific terms are modified
• Courts may reform provisions to make them legally enforceable

Conflict Resolution:
• These Terms supersede previous agreements between the parties
• Conflicts between these Terms and other documents are resolved in favor of these Terms
• Updates to these Terms will specify how conflicts are resolved
• Legal precedence follows established legal principles''';
  }

  String _getChangesToTermsContent() {
    return '''We may update these Terms from time to time as our Service evolves.

Update Process:
• We will provide notice of material changes to these Terms
• Notice may be provided through the Service, email, or other communication methods
• Users will have an opportunity to review changes before they take effect
• Continued use of the Service after changes indicates acceptance

Types of Changes:
• Legal and regulatory updates to maintain compliance
• Service enhancements that require Terms modifications
• Clarifications and improvements to Terms language
• Changes in business model or Service offerings

User Options:
• Users may discontinue use of the Service if they disagree with changes
• Account deletion is available before changes take effect
• We encourage users to review changes carefully
• Contact us with questions about Terms updates

Effective Date:
• Changes become effective on the date specified in the update notice
• The effective date will not be earlier than required by applicable law
• Emergency changes may take effect immediately for security or legal reasons
• Date of last update is displayed with the current Terms

Version Control:
• We maintain version control for Terms updates
• Previous versions may be available upon request
• Significant changes will be summarized for user convenience
• Legal archives are maintained as required by law

Communication:
• We will use reasonable efforts to communicate changes to users
• Primary communication will be through the Service interface
• Email notifications for significant changes
• Users are responsible for staying informed about Terms updates''';
  }

  String _getContactContent() {
    return '''For questions about these Terms of Service or our Service, please contact us using the following information.

General Inquiries:
• Email: legal@abtaapp.com
• Response time: Within 3-5 business days
• Subject line: Terms of Service Inquiry
• Include relevant details about your question or concern

Legal Matters:
• Email: legal@abtaapp.com
• For formal legal notices and disputes
• Include full contact information and nature of inquiry
• Legal responses may require additional time for review

Service Support:
• In-app support through the help section
• Email: support@abtaapp.com
• For technical issues and Service-related questions
• Support available during business hours

Business Operations:
• Email: business@abtaapp.com
• For partnership inquiries and business development
• Commercial matters and enterprise services
• Strategic collaboration opportunities

Mailing Address:
Transport Professional Services
Legal Department
Business Registry Building
Commercial District
Mumbai, Maharashtra 400001
India

Response Times:
• General inquiries: 3-5 business days
• Legal matters: 5-10 business days
• Support issues: 24-48 hours
• Emergency matters: As soon as reasonably possible

We are committed to addressing your questions and concerns promptly and professionally. Please provide as much detail as possible to help us respond effectively to your inquiry.''';
  }
}

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'accounts.dart';
import 'validate_upload.dart';

class AddNewBillPage extends StatelessWidget {
  final Account? defaultAccount;

  const AddNewBillPage({super.key, this.defaultAccount});

  Future<void> _pickStatement(BuildContext context) async {
    try {
      FilePickerResult? result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
      );

      if (result != null && result.files.single.path != null) {
        final fileName = result.files.single.name;
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Selected: $fileName')),
          );

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (_) => const ValidateUploadPage(
                source: ValidateUploadSource.eBill,
              ),
            ),
          );
        }
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error picking file: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Add New Bill',
              style: textTheme.displaySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),

            // Upload Instructions
            Text(
              'Upload Instructions:',
              style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            _buildInstructionItem(
              context,
              '1.',
              'The file format of the statement must be PDF.',
            ),
            _buildInstructionItem(
              context,
              '2.',
              'The PDF should not be the photocopies in images. The best method is uploading the statement that are downloaded from your bank.',
            ),
            _buildInstructionItem(
              context,
              '3.',
              'The app will process the data automatically. However, it is recommended to review and check if there are any mistakes before importing. The app would pop-up a window for you to do so.',
            ),

            const Spacer(),

            // Import Account Section
            Text(
              'Import for This Account:',
              style: textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildAccountSelector(context),
            const Divider(height: 32),

            // Upload Button
            Center(
              child: ElevatedButton.icon(
                onPressed: () => _pickStatement(context),
                icon: const Icon(Icons.upload, color: Colors.white),
                label: const Text(
                  'Upload Statement',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 48,
                    vertical: 16,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(24),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 48),
          ],
        ),
      ),
    );
  }

  Widget _buildInstructionItem(
    BuildContext context,
    String number,
    String text,
  ) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, bottom: 8.0),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(number, style: Theme.of(context).textTheme.bodyMedium),
          const SizedBox(width: 8),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
        ],
      ),
    );
  }

  Widget _buildAccountSelector(BuildContext context) {
    final account = defaultAccount;
    final accountLabel = account == null
        ? 'Select an account'
        : 'Account: ${account.name}${account.last4.isNotEmpty ? ' (**** ${account.last4})' : ''}';

    return InkWell(
      onTap: () {
        // Mock - no functionality
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Account selection coming soon!')),
        );
      },
      child: Row(
        children: [
          const Icon(Icons.person_outline, size: 32),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              accountLabel,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}

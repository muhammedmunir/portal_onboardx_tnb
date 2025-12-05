import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:portal_onboardx/services/manager_service.dart';
import 'package:portal_onboardx/models/document_model.dart';
import 'package:portal_onboardx/widgets/document_card.dart';
import 'package:portal_onboardx/utils/constants.dart';
import 'package:portal_onboardx/utils/helpers.dart';

class DocumentManagementScreen extends StatefulWidget {
  const DocumentManagementScreen({super.key});

  @override
  State<DocumentManagementScreen> createState() => _DocumentManagementScreenState();
}

class _DocumentManagementScreenState extends State<DocumentManagementScreen> {
  final List<String> _filterOptions = ['All', 'Pending', 'Approved', 'Rejected', 'Under Review'];
  String _selectedFilter = 'All';
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final managerService = context.watch<ManagerService>();
    final documents = managerService.documents;

    // Filter documents based on selected filter and search query
    final filteredDocuments = documents.where((doc) {
      final matchesFilter = _selectedFilter == 'All' || 
          doc.status.toString().split('.').last.toLowerCase() == _selectedFilter.toLowerCase().replaceAll(' ', '');
      final matchesSearch = doc.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          doc.description.toLowerCase().contains(_searchQuery.toLowerCase()) ||
          doc.uploadedByName.toLowerCase().contains(_searchQuery.toLowerCase());
      return matchesFilter && matchesSearch;
    }).toList();

    final pendingCount = documents.where((doc) => doc.status == DocumentStatus.pending).length;
    final approvedCount = documents.where((doc) => doc.status == DocumentStatus.approved).length;
    final rejectedCount = documents.where((doc) => doc.status == DocumentStatus.rejected).length;

    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        children: [
          // Header with Statistics
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Column(
                children: [
                  Row(
                    children: [
                      const Icon(Icons.folder, color: AppColors.primaryColor, size: 24),
                      const SizedBox(width: 12),
                      const Text(
                        'Document Management',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Spacer(),
                      ElevatedButton.icon(
                        onPressed: _uploadNewDocument,
                        icon: const Icon(Icons.upload),
                        label: const Text('Upload Document'),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryColor,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  // Statistics Row
                  Row(
                    children: [
                      _buildStatCard(
                        'Total Documents',
                        documents.length.toString(),
                        Colors.blue,
                        Icons.description,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        'Pending Review',
                        pendingCount.toString(),
                        Colors.orange,
                        Icons.pending,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        'Approved',
                        approvedCount.toString(),
                        Colors.green,
                        Icons.verified,
                      ),
                      const SizedBox(width: 12),
                      _buildStatCard(
                        'Rejected',
                        rejectedCount.toString(),
                        Colors.red,
                        Icons.cancel,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Search and Filter Bar
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Row(
                children: [
                  // Search Field
                  Expanded(
                    child: TextField(
                      onChanged: (value) {
                        setState(() {
                          _searchQuery = value;
                        });
                      },
                      decoration: InputDecoration(
                        hintText: 'Search documents...',
                        prefixIcon: const Icon(Icons.search),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 12),
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  // Filter Dropdown
                  DropdownButton<String>(
                    value: _selectedFilter,
                    items: _filterOptions.map((String filter) {
                      return DropdownMenuItem<String>(
                        value: filter,
                        child: Text(filter),
                      );
                    }).toList(),
                    onChanged: (String? newValue) {
                      setState(() {
                        _selectedFilter = newValue!;
                      });
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),

          // Documents List
          Expanded(
            child: filteredDocuments.isEmpty
                ? _buildEmptyState()
                : ListView.builder(
                    itemCount: filteredDocuments.length,
                    itemBuilder: (context, index) {
                      final document = filteredDocuments[index];
                      return DocumentCard(
                        document: document,
                        onTap: () => _viewDocumentDetails(document),
                        onReview: document.status == DocumentStatus.pending 
                            ? () => _reviewDocument(document)
                            : null,
                        showActions: true,
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color, IconData icon) {
    return Expanded(
      child: Card(
        elevation: 2,
        color: color.withOpacity(0.05),
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(6),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Icon(icon, color: color, size: 16),
                  ),
                  const Spacer(),
                  Text(
                    value,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.folder_open,
            size: 64,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            _selectedFilter == 'All' ? 'No documents found' : 'No $_selectedFilter documents',
            style: const TextStyle(
              fontSize: 18,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            _searchQuery.isNotEmpty 
                ? 'Try adjusting your search terms'
                : 'Upload a new document to get started',
            style: TextStyle(
              fontSize: 14,
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          if (_searchQuery.isEmpty)
            ElevatedButton.icon(
              onPressed: _uploadNewDocument,
              icon: const Icon(Icons.upload),
              label: const Text('Upload First Document'),
            ),
        ],
      ),
    );
  }

  void _uploadNewDocument() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Upload Document'),
        content: const Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('This feature will be implemented in the next update.'),
            SizedBox(height: 8),
            Text('You will be able to:'),
            SizedBox(height: 4),
            Text('• Select files from your device'),
            Text('• Add document metadata'),
            Text('• Set access permissions'),
            Text('• Track upload progress'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('OK'),
          ),
        ],
      ),
    );
  }

  void _viewDocumentDetails(Document document) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(document.title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                document.description,
                style: const TextStyle(fontSize: 14),
              ),
              const SizedBox(height: 16),
              _buildDetailRow('File Name', document.fileName),
              _buildDetailRow('File Type', document.fileType),
              _buildDetailRow('File Size', '${document.fileSize} MB'),
              _buildDetailRow('Uploaded By', document.uploadedByName),
              _buildDetailRow('Upload Date', document.uploadedAt.formattedDate),
              if (document.reviewedBy != null) ...[
                _buildDetailRow('Reviewed By', document.reviewedBy!),
                _buildDetailRow('Review Date', document.reviewedAt!.formattedDate),
              ],
              if (document.reviewComments != null) ...[
                const SizedBox(height: 8),
                const Text(
                  'Review Comments:',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text(document.reviewComments!),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
          if (document.status == DocumentStatus.pending)
            ElevatedButton(
              onPressed: () {
                Navigator.pop(context);
                _reviewDocument(document);
              },
              child: const Text('Review'),
            ),
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(
              '$label:',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  void _reviewDocument(Document document) {
    showDialog(
      context: context,
      builder: (context) => DocumentReviewDialog(
        document: document,
        onReviewSubmitted: (status, comments) {
          final managerService = context.read<ManagerService>();
          // In real app, this would call managerService.reviewDocument
          Helpers.showSuccessSnackBar(context, 'Document review submitted successfully');
          Navigator.pop(context);
        },
      ),
    );
  }
}

class DocumentReviewDialog extends StatefulWidget {
  final Document document;
  final Function(DocumentStatus, String)? onReviewSubmitted;

  const DocumentReviewDialog({
    super.key,
    required this.document,
    this.onReviewSubmitted,
  });

  @override
  State<DocumentReviewDialog> createState() => _DocumentReviewDialogState();
}

class _DocumentReviewDialogState extends State<DocumentReviewDialog> {
  DocumentStatus _selectedStatus = DocumentStatus.approved;
  final TextEditingController _commentsController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Review Document'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.document.title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Uploaded by: ${widget.document.uploadedByName}',
              style: TextStyle(color: Colors.grey[600]),
            ),
            const SizedBox(height: 16),
            const Text(
              'Review Status:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            DropdownButtonFormField<DocumentStatus>(
              value: _selectedStatus,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                contentPadding: EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              ),
              items: [
                DropdownMenuItem(
                  value: DocumentStatus.approved,
                  child: Row(
                    children: [
                      Icon(Icons.check_circle, color: Colors.green),
                      const SizedBox(width: 8),
                      const Text('Approve'),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: DocumentStatus.rejected,
                  child: Row(
                    children: [
                      Icon(Icons.cancel, color: Colors.red),
                      const SizedBox(width: 8),
                      const Text('Reject'),
                    ],
                  ),
                ),
                DropdownMenuItem(
                  value: DocumentStatus.underReview,
                  child: Row(
                    children: [
                      Icon(Icons.reviews, color: Colors.orange),
                      const SizedBox(width: 8),
                      const Text('Under Review'),
                    ],
                  ),
                ),
              ],
              onChanged: (DocumentStatus? newValue) {
                setState(() {
                  _selectedStatus = newValue!;
                });
              },
            ),
            const SizedBox(height: 16),
            const Text(
              'Comments:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _commentsController,
              maxLines: 4,
              decoration: const InputDecoration(
                hintText: 'Enter your review comments...',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: () {
            widget.onReviewSubmitted?.call(_selectedStatus, _commentsController.text);
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primaryColor,
          ),
          child: const Text('Submit Review'),
        ),
      ],
    );
  }

  @override
  void dispose() {
    _commentsController.dispose();
    super.dispose();
  }
}

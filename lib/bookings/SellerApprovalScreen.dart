import 'package:business/Widgets/custom_snackbar.dart';
import 'package:business/Widgets/images_widget.dart';
import 'package:business/models/user_merchart.dart';
import 'package:business/services/api_calls.dart';
import 'package:business/theme/palette.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:http/http.dart' as http;

class SellerApprovalScreen extends StatefulWidget {
  final Map<String, dynamic> book;
  final merchant_model vender;

  const SellerApprovalScreen({
    super.key,
    required this.book,
    required this.vender,
  });

  @override
  State<SellerApprovalScreen> createState() => _SellerApprovalScreenState();
}

class _SellerApprovalScreenState extends State<SellerApprovalScreen> {
  String? _decision; // "approved" | "rejected" | "rescheduled"
  final TextEditingController _reasonController = TextEditingController();
  DateTime? _newInspectionDate;
  bool _isSubmitting = false;

  // Cache decoded images to prevent CPU thrashing during state updates
  final List<Uint8List> _decodedImages = [];

  @override
  void initState() {
    super.initState();
    _initializeImages();
  }

  void _initializeImages() {
    try {
      if (widget.book['produc_front_images'] != null) {
        _decodedImages.add(base64Decode(widget.book['produc_front_images']));
      }
      if (widget.book['produc_back_images'] != null) {
        _decodedImages.add(base64Decode(widget.book['produc_back_images']));
      }
      if (widget.book['produc_side_images'] != null) {
        _decodedImages.add(base64Decode(widget.book['produc_side_images']));
      }
    } catch (e) {
      // Handle fallback or corrupted base64 entries silently
    }
  }

  @override
  void dispose() {
    _reasonController.dispose();
    super.dispose();
  }

  // Formats DateTime safely to string without relying on extra external bulky libraries
  String _formatDateTime(DateTime dt) {
    final year = dt.year;
    final month = dt.month.toString().padLeft(2, '0');
    final day = dt.day.toString().padLeft(2, '0');
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return "$year-$month-$day $hour:$minute";
  }

  Future<void> _submitDecision() async {
    if (_decision == null) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please select a decision')));
      return;
    }

    if (_decision == 'rejected' && _reasonController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please provide a reason for rejection')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      call_api call = call_api();
      Map<String, dynamic> messageDate = await call.decide(
        widget.book['bookedId'],
        widget.book['bookedDate'],
        _decision != 'rejected' ? 'awaiting_agent_assignment' : 'rejected',
        _reasonController.text,
        widget.vender.authorization,
      );
      if (messageDate['message'] == 'Update successful') {
        if ((widget.vender.referralCode != "" ||
                widget.vender.referralCode != null) &&
            _decision != 'rejected') {
          await getBusinessAgent(_decision!);
        }
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Decision submitted successfully')),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${messageDate['message']}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  requestBuyerRefund(String merchantUid) async {
    call_api call = call_api();
    Map<String, dynamic> trans_response = await call.verifySubscription(
      widget.book['bookedId'],
      widget.vender.authorization,
    );
    final Uri url = Uri.parse('https://aflaosi.com/api/merchant/withdrawal');
    try {
      final response = await http.post(
        url,
        headers: {
          'Content-Type': 'application/json',
          'authorization': 'Bearer ${widget.vender.authorization}',
        },
        body: jsonEncode({
          'merchant_uid': merchantUid,
          'amount': (trans_response['amount'] / 100)
              .toString(), // The backend parses it from string safely
        }),
      );

      final Map<String, dynamic> responseData = jsonDecode(response.body);
      customSnackBar(
        "Response",
        responseData['message'],
        responseData['success'] == true ? Palette.success : Palette.error,
      );
      //return responseData;
    } catch (error) {
      customSnackBar(
        "Response",
        'Network connection failed: ${error.toString()}',
        Palette.error,
      );
    }
  }

  getBusinessAgent(String decision) async {
    call_api call = call_api();
    Map<String, dynamic> agnt = await call.getAgent(
      widget.vender.referralCode,
      widget.vender.authorization,
    );
    if (decision != "rejected") {
      await call.updateBooking(
        widget.book['bookedId'],
        agnt['agentId'],
        agnt['fName'],
        agnt['agentPhoneNumber'],
        "ENGAGED",
        widget.vender.authorization,
      );
      await call.notify(agnt['AgentToken'], "NEW_INSPECTION", {
        "peerId": agnt['agentId'],
        "click_action": 'FLUTTER_NOTIFICATION_CLICK',
      }, widget.vender.authorization);
    } else {
      await requestBuyerRefund(agnt['agentId']);
    }
  }

  Future<void> _rescheduleInspection() async {
    if (_newInspectionDate == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please select a new inspection date')),
      );
      return;
    }

    setState(() => _isSubmitting = true);

    try {
      call_api call = call_api();
      // Fixed: Formatted the DateTime cleanly into a String structure before hitting API routes
      Map<String, dynamic> messageDate = await call.decide(
        widget.book['bookedId'],
        _newInspectionDate!,
        'rescheduled', // Express explicitly instead of passing dynamic variable flags directly
        _reasonController.text,
        widget.vender.authorization,
      );

      if (messageDate['message'] == 'Update successful') {
        if (widget.vender.referralCode != "" ||
            widget.vender.referralCode != null) {
          await getBusinessAgent("rescheduled");
        }

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Inspection rescheduled successfully')),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${messageDate['message']}')),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Failed: $e')));
    } finally {
      setState(() => _isSubmitting = false);
    }
  }

  Future<void> _pickRescheduleDate() async {
    final DateTime? date = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );

    if (date != null) {
      final TimeOfDay? time = await showTimePicker(
        context: context,
        initialTime: const TimeOfDay(hour: 10, minute: 0),
      );

      if (time != null) {
        setState(() {
          _newInspectionDate = DateTime(
            date.year,
            date.month,
            date.day,
            time.hour,
            time.minute,
          );
        });
      }
    }
  }

  Widget _buildDecisionOptions() {
    return Column(
      children: [
        RadioListTile<String>(
          title: const Text('Approve Inspection'),
          value: 'approved',
          groupValue: _decision,
          activeColor: Colors.deepPurple,
          onChanged: (value) => setState(() => _decision = value),
        ),
        RadioListTile<String>(
          title: const Text('Reject Inspection'),
          value: 'rejected',
          groupValue: _decision,
          activeColor: Colors.deepPurple,
          onChanged: (value) => setState(() => _decision = value),
        ),
        RadioListTile<String>(
          title: const Text('Reschedule Inspection'),
          value: 'rescheduled',
          groupValue: _decision,
          activeColor: Colors.deepPurple,
          onChanged: (value) => setState(() => _decision = value),
        ),
      ],
    );
  }

  Widget _buildRejectionReason() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        TextField(
          controller: _reasonController,
          decoration: InputDecoration(
            labelText: _decision == 'rescheduled'
                ? 'Reason for rescheduling (Optional)'
                : 'Reason for rejection',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          ),
          maxLines: 3,
        ),
      ],
    );
  }

  Widget _buildRescheduleSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 12),
        Text(
          _newInspectionDate == null
              ? 'No new date selected'
              : 'New Date: ${_formatDateTime(_newInspectionDate!)}', // Fixed layout string formatting
          style: const TextStyle(
            fontWeight: FontWeight.w500,
            color: Colors.deepPurple,
          ),
        ),
        const SizedBox(height: 8),
        ElevatedButton.icon(
          icon: const Icon(Icons.date_range, color: Colors.white),
          label: const Text(
            'Pick New Date',
            style: TextStyle(color: Colors.white),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.deepPurple,
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
          onPressed: _pickRescheduleDate,
        ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return ElevatedButton(
      onPressed: _isSubmitting
          ? null
          : _decision == 'rescheduled'
          ? _rescheduleInspection
          : _submitDecision,
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.deepPurple,
        minimumSize: const Size(double.infinity, 50),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
      child: _isSubmitting
          ? const SizedBox(
              height: 20,
              width: 20,
              child: CircularProgressIndicator(
                color: Colors.white,
                strokeWidth: 2,
              ),
            )
          : Text(
              _decision == 'rescheduled'
                  ? 'Submit Reschedule'
                  : 'Submit Decision',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: Colors.white,
              ),
            ),
    );
  }

  Widget _buildBookingInfoCard() {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      margin: const EdgeInsets.symmetric(vertical: 12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_decodedImages.isNotEmpty)
              SizedBox(
                height: 200,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: ImageAnimation(imageUrls: _decodedImages),
                ),
              ),
            const SizedBox(height: 12),
            Text(
              'Item: ${widget.book['item_name'] ?? 'N/A'}',
              style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 6),
            Text(
              'Buyer: ${widget.book['contact_person_name'] ?? 'N/A'}',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 6),
            Text(
              'Inspection Date: ${widget.book['bookedDate'] ?? 'N/A'}',
              style: const TextStyle(fontSize: 14),
            ),
            const SizedBox(height: 6),
            const Text(
              'You will be call or chat by the assigned field agent',
              style: TextStyle(
                fontSize: 14,
                fontStyle: FontStyle.italic,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
           backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.transparent,
         title: const Text(
          "INSPECTION REQUEST",
          style: TextStyle(color: Colors.black),
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.black87),
          onPressed: () => Get.back(),
        ),
      ),
    
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            _buildBookingInfoCard(),
            const SizedBox(height: 16),
            const Text(
              'Your Decision:',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            _buildDecisionOptions(),
            if (_decision == 'rejected' || _decision == 'rescheduled')
              _buildRejectionReason(),
            if (_decision == 'rescheduled') _buildRescheduleSection(),
            const SizedBox(height: 24),
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }
}

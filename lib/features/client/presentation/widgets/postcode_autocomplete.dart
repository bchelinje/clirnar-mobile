import 'package:flutter/material.dart';
import '../../../../core/services/postcode_service.dart';

class PostcodeAutocomplete extends StatefulWidget {
  final TextEditingController controller;
  final Function(PostcodeResult) onPostcodeSelected;
  final String? label;
  final String? hint;

  const PostcodeAutocomplete({
    super.key,
    required this.controller,
    required this.onPostcodeSelected,
    this.label,
    this.hint,
  });

  @override
  State<PostcodeAutocomplete> createState() => _PostcodeAutocompleteState();
}

class _PostcodeAutocompleteState extends State<PostcodeAutocomplete> {
  final PostcodeService _postcodeService = PostcodeService();
  List<String> _suggestions = [];
  bool _isLoading = false;
  String _lastQuery = '';

  Future<void> _onChanged(String value) async {
    // Avoid duplicate searches
    if (value == _lastQuery) return;
    _lastQuery = value;

    if (value.length < 2) {
      setState(() {
        _suggestions = [];
      });
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final suggestions = await _postcodeService.autocomplete(value);
      setState(() {
        _suggestions = suggestions;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
        _suggestions = [];
      });
    }
  }

  Future<void> _selectPostcode(String postcode) async {
    widget.controller.text = postcode;
    setState(() {
      _suggestions = [];
    });

    // Get full postcode details
    final details = await _postcodeService.getPostcodeDetails(postcode);
    if (details != null) {
      widget.onPostcodeSelected(details);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: widget.controller,
          decoration: InputDecoration(
            labelText: widget.label ?? 'Postcode',
            hintText: widget.hint ?? 'Enter UK postcode',
            prefixIcon: const Icon(Icons.location_on),
            suffixIcon: _isLoading
                ? const Padding(
                    padding: EdgeInsets.all(12.0),
                    child: SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
          ),
          onChanged: _onChanged,
          textInputAction: TextInputAction.done,
          textCapitalization: TextCapitalization.characters,
        ),
        if (_suggestions.isNotEmpty) ...[
          const SizedBox(height: 8),
          Card(
            elevation: 4,
            child: ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _suggestions.length,
              itemBuilder: (context, index) {
                final postcode = _suggestions[index];
                return ListTile(
                  leading: const Icon(Icons.location_city, size: 20),
                  title: Text(
                    PostcodeService.formatPostcode(postcode),
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  dense: true,
                  onTap: () => _selectPostcode(postcode),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

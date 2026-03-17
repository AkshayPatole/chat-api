import 'package:get_storage/get_storage.dart';

class NotificationSettingsManager {
  static final NotificationSettingsManager _instance = NotificationSettingsManager._internal();

  factory NotificationSettingsManager() => _instance;

  NotificationSettingsManager._internal();

  final _box = GetStorage();

  // Get all notification settings based on your API response structure
  Map<String, dynamic> getAllSettings({required String storageKey}) {
    final data = _box.read(storageKey);

    if (data == null) return {};

    try {
      final Map<String, dynamic> jsonData = Map<String, dynamic>.from(data);
      
      // Check if this is the notification channels response
      if (jsonData.containsKey('channels')) {
        return _processChannelsResponse(jsonData);
      }
      
      // Check if this is the old configs format
      if (jsonData.containsKey('configs')) {
        return _processConfigsResponse(jsonData);
      }
      
      // If it's already processed data, return as is
      return jsonData;
    } catch (e) {
      return {};
    }
  }

  // Process the channels response format from your API
  Map<String, dynamic> _processChannelsResponse(Map<String, dynamic> jsonData) {
    final List<dynamic> channels = jsonData['channels'] ?? [];
    final Map<String, dynamic> settingsMap = {};

    for (var channel in channels) {
      if (channel is Map<String, dynamic>) {
        final String name = (channel['name'] ?? '').toString().toLowerCase().trim();
        final bool isActive = channel['is_active'] ?? false;
        final String channelId = channel['channel_id'] ?? '';
        
        // Map channel names to standard keys
        String key = _mapChannelNameToKey(name);
        settingsMap[key] = isActive;
        
        // Also store channel ID for reference
        settingsMap['${key}_channel_id'] = channelId;
      }
    }

    return settingsMap;
  }

  // Process the old configs response format
  Map<String, dynamic> _processConfigsResponse(Map<String, dynamic> jsonData) {
    final List<dynamic> configs = jsonData['configs'] ?? [];
    final Map<String, dynamic> settingsMap = {};

    for (var config in configs) {
      if (config is Map<String, dynamic>) {
        final String key = config['key'] ?? '';
        final dynamic value = config['value'];
        if (key.isNotEmpty) {
          settingsMap[key] = value;
        }
      }
    }

    return settingsMap;
  }

  // Map channel names from API to standard keys
  String _mapChannelNameToKey(String channelName) {
    switch (channelName) {
      case 'whatsapp':
      case 'whatsapp ':  // Note the space in your response
        return 'whatsapp';
      case 'sms':
        return 'sms';
      case 'email':
        return 'email';
      case 'call':
        return 'call';
      case 'robo-call':
      case 'robo call':
        return 'robo-call';
      case 'push':
      case 'push notification':
        return 'push';
      default:
        // Return the cleaned channel name as fallback
        return channelName.replaceAll(' ', '').toLowerCase();
    }
  }

  // Get specific channel status
  bool getChannelStatus(String channelName, {required String storageKey}) {
    final settings = getAllSettings(storageKey: storageKey);
    return settings[channelName] ?? false;
  }

  // Get channel ID for a specific channel
  String? getChannelId(String channelName, {required String storageKey}) {
    final settings = getAllSettings(storageKey: storageKey);
    return settings['${channelName}_channel_id'];
  }

  // Get all active channels
  List<String> getActiveChannels({required String storageKey}) {
    final settings = getAllSettings(storageKey: storageKey);
    final List<String> activeChannels = [];

    settings.forEach((key, value) {
      if (!key.endsWith('_channel_id') && value == true) {
        activeChannels.add(key);
      }
    });

    return activeChannels;
  }

  // Update a specific channel setting (for local updates)
  void updateChannelSetting(String channelName, bool isActive, {required String storageKey}) {
    final currentData = _box.read(storageKey) ?? {};
    final settings = getAllSettings(storageKey: storageKey);
    settings[channelName] = isActive;
    
    // Save back to storage (you might want to maintain the original structure)
    _box.write(storageKey, {
      ...currentData,
      'processed_settings': settings,
    });
  }

  // Clear all notification settings
  void clearSettings({required String storageKey}) {
    _box.remove(storageKey);
  }
}
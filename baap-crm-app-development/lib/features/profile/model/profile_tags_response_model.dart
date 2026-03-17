class ProfileTagsResponseModel {
  String? name;
  List<Item>? item;

  ProfileTagsResponseModel({
    this.name,
    this.item,
  });

  ProfileTagsResponseModel copyWith({
    String? name,
    List<Item>? item,
  }) =>
      ProfileTagsResponseModel(
        name: name ?? this.name,
        item: item ?? this.item,
      );

  static ProfileTagsResponseModel? fromJson(response) {}
}

class Item {
  String? id;
  String? name;
  Request? request;
  List<dynamic>? response;

  Item({
    this.id,
    this.name,
    this.request,
    this.response,
  });

  Item copyWith({
    String? id,
    String? name,
    Request? request,
    List<dynamic>? response,
  }) =>
      Item(
        id: id ?? this.id,
        name: name ?? this.name,
        request: request ?? this.request,
        response: response ?? this.response,
      );
}

class Request {
  Auth? auth;
  String? method;
  List<dynamic>? header;
  Body? body;
  Url? url;

  Request({
    this.auth,
    this.method,
    this.header,
    this.body,
    this.url,
  });

  Request copyWith({
    Auth? auth,
    String? method,
    List<dynamic>? header,
    Body? body,
    Url? url,
  }) =>
      Request(
        auth: auth ?? this.auth,
        method: method ?? this.method,
        header: header ?? this.header,
        body: body ?? this.body,
        url: url ?? this.url,
      );
}

class Auth {
  String? type;
  List<Bearer>? bearer;

  Auth({
    this.type,
    this.bearer,
  });

  Auth copyWith({
    String? type,
    List<Bearer>? bearer,
  }) =>
      Auth(
        type: type ?? this.type,
        bearer: bearer ?? this.bearer,
      );
}

class Bearer {
  String? key;
  String? value;
  String? type;

  Bearer({
    this.key,
    this.value,
    this.type,
  });

  Bearer copyWith({
    String? key,
    String? value,
    String? type,
  }) =>
      Bearer(
        key: key ?? this.key,
        value: value ?? this.value,
        type: type ?? this.type,
      );
}

class Body {
  String? mode;
  String? raw;
  Options? options;

  Body({
    this.mode,
    this.raw,
    this.options,
  });

  Body copyWith({
    String? mode,
    String? raw,
    Options? options,
  }) =>
      Body(
        mode: mode ?? this.mode,
        raw: raw ?? this.raw,
        options: options ?? this.options,
      );
}

class Options {
  Raw? raw;

  Options({
    this.raw,
  });

  Options copyWith({
    Raw? raw,
  }) =>
      Options(
        raw: raw ?? this.raw,
      );
}

class Raw {
  String? language;

  Raw({
    this.language,
  });

  Raw copyWith({
    String? language,
  }) =>
      Raw(
        language: language ?? this.language,
      );
}

class Url {
  String? raw;
  List<String>? host;
  String? port;
  List<String>? path;
  List<Query>? query;

  Url({
    this.raw,
    this.host,
    this.port,
    this.path,
    this.query,
  });

  Url copyWith({
    String? raw,
    List<String>? host,
    String? port,
    List<String>? path,
    List<Query>? query,
  }) =>
      Url(
        raw: raw ?? this.raw,
        host: host ?? this.host,
        port: port ?? this.port,
        path: path ?? this.path,
        query: query ?? this.query,
      );
}

class Query {
  String? key;
  String? value;

  Query({
    this.key,
    this.value,
  });

  Query copyWith({
    String? key,
    String? value,
  }) =>
      Query(
        key: key ?? this.key,
        value: value ?? this.value,
      );
}

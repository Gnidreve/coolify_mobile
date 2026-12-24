//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class HostingerApi {
  HostingerApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Purchase a Hostinger VPS and create a linked server
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> createHostingerServerWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/servers/hostinger';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'POST',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Purchase a Hostinger VPS and create a linked server
  Future<void> createHostingerServer() async {
    final response = await createHostingerServerWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Get Hostinger VPS plans and prices
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getHostingerCatalogWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/hostinger/catalog';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Get Hostinger VPS plans and prices
  Future<void> getHostingerCatalog() async {
    final response = await getHostingerCatalogWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Get Hostinger VPS data centers
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getHostingerDataCentersWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/hostinger/data-centers';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Get Hostinger VPS data centers
  Future<void> getHostingerDataCenters() async {
    final response = await getHostingerDataCentersWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Get Hostinger post-install scripts
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getHostingerPostInstallScriptsWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/hostinger/post-install-scripts';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Get Hostinger post-install scripts
  Future<void> getHostingerPostInstallScripts() async {
    final response = await getHostingerPostInstallScriptsWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Get Hostinger account SSH keys
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getHostingerSshKeysWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/hostinger/ssh-keys';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Get Hostinger account SSH keys
  Future<void> getHostingerSshKeys() async {
    final response = await getHostingerSshKeysWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Get Hostinger VPS operating system templates
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> getHostingerTemplatesWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/hostinger/templates';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'GET',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Get Hostinger VPS operating system templates
  Future<void> getHostingerTemplates() async {
    final response = await getHostingerTemplatesWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }
}

//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class VulnerabilitiesApi {
  VulnerabilitiesApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Get application vulnerabilities
  ///
  /// Get the security status, the scanned images, and the vulnerabilities of an application.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Application UUID
  ///
  /// * [String] state:
  ///   Comma-separated finding states: fixed, no_fix, ignored. All when not sent.
  ///
  /// * [String] severity:
  ///   Comma-separated severities: critical, high, medium, low, unknown.
  ///
  /// * [String] image:
  ///   Only the findings of this scanned image ref.
  ///
  /// * [String] search:
  ///   Text in the vulnerability ID, an alias, the package, or the version.
  ///
  /// * [int] page:
  ///
  /// * [int] perPage:
  Future<Response> getApplicationVulnerabilitiesWithHttpInfo(String uuid, { String? state, String? severity, String? image, String? search, int? page, int? perPage, }) async {
    // ignore: prefer_const_declarations
    final path = r'/applications/{uuid}/vulnerabilities'
      .replaceAll('{uuid}', uuid);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (state != null) {
      queryParams.addAll(_queryParams('', 'state', state));
    }
    if (severity != null) {
      queryParams.addAll(_queryParams('', 'severity', severity));
    }
    if (image != null) {
      queryParams.addAll(_queryParams('', 'image', image));
    }
    if (search != null) {
      queryParams.addAll(_queryParams('', 'search', search));
    }
    if (page != null) {
      queryParams.addAll(_queryParams('', 'page', page));
    }
    if (perPage != null) {
      queryParams.addAll(_queryParams('', 'per_page', perPage));
    }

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

  /// Get application vulnerabilities
  ///
  /// Get the security status, the scanned images, and the vulnerabilities of an application.
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Application UUID
  ///
  /// * [String] state:
  ///   Comma-separated finding states: fixed, no_fix, ignored. All when not sent.
  ///
  /// * [String] severity:
  ///   Comma-separated severities: critical, high, medium, low, unknown.
  ///
  /// * [String] image:
  ///   Only the findings of this scanned image ref.
  ///
  /// * [String] search:
  ///   Text in the vulnerability ID, an alias, the package, or the version.
  ///
  /// * [int] page:
  ///
  /// * [int] perPage:
  Future<ResourceVulnerabilities?> getApplicationVulnerabilities(String uuid, { String? state, String? severity, String? image, String? search, int? page, int? perPage, }) async {
    final response = await getApplicationVulnerabilitiesWithHttpInfo(uuid,  state: state, severity: severity, image: image, search: search, page: page, perPage: perPage, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ResourceVulnerabilities',) as ResourceVulnerabilities;
    
    }
    return null;
  }

  /// Get database vulnerabilities
  ///
  /// Get the security status, the scanned image, and the vulnerabilities of a standalone database.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Database UUID
  ///
  /// * [String] state:
  ///   Comma-separated finding states: fixed, no_fix, ignored. All when not sent.
  ///
  /// * [String] severity:
  ///   Comma-separated severities: critical, high, medium, low, unknown.
  ///
  /// * [String] image:
  ///   Only the findings of this scanned image ref.
  ///
  /// * [String] search:
  ///   Text in the vulnerability ID, an alias, the package, or the version.
  ///
  /// * [int] page:
  ///
  /// * [int] perPage:
  Future<Response> getDatabaseVulnerabilitiesWithHttpInfo(String uuid, { String? state, String? severity, String? image, String? search, int? page, int? perPage, }) async {
    // ignore: prefer_const_declarations
    final path = r'/databases/{uuid}/vulnerabilities'
      .replaceAll('{uuid}', uuid);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (state != null) {
      queryParams.addAll(_queryParams('', 'state', state));
    }
    if (severity != null) {
      queryParams.addAll(_queryParams('', 'severity', severity));
    }
    if (image != null) {
      queryParams.addAll(_queryParams('', 'image', image));
    }
    if (search != null) {
      queryParams.addAll(_queryParams('', 'search', search));
    }
    if (page != null) {
      queryParams.addAll(_queryParams('', 'page', page));
    }
    if (perPage != null) {
      queryParams.addAll(_queryParams('', 'per_page', perPage));
    }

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

  /// Get database vulnerabilities
  ///
  /// Get the security status, the scanned image, and the vulnerabilities of a standalone database.
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Database UUID
  ///
  /// * [String] state:
  ///   Comma-separated finding states: fixed, no_fix, ignored. All when not sent.
  ///
  /// * [String] severity:
  ///   Comma-separated severities: critical, high, medium, low, unknown.
  ///
  /// * [String] image:
  ///   Only the findings of this scanned image ref.
  ///
  /// * [String] search:
  ///   Text in the vulnerability ID, an alias, the package, or the version.
  ///
  /// * [int] page:
  ///
  /// * [int] perPage:
  Future<ResourceVulnerabilities?> getDatabaseVulnerabilities(String uuid, { String? state, String? severity, String? image, String? search, int? page, int? perPage, }) async {
    final response = await getDatabaseVulnerabilitiesWithHttpInfo(uuid,  state: state, severity: severity, image: image, search: search, page: page, perPage: perPage, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ResourceVulnerabilities',) as ResourceVulnerabilities;
    
    }
    return null;
  }

  /// Get service vulnerabilities
  ///
  /// Get the security status, the scanned images, and the vulnerabilities of the applications and databases of a service.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Service UUID
  ///
  /// * [String] state:
  ///   Comma-separated finding states: fixed, no_fix, ignored. All when not sent.
  ///
  /// * [String] severity:
  ///   Comma-separated severities: critical, high, medium, low, unknown.
  ///
  /// * [String] image:
  ///   Only the findings of this scanned image ref.
  ///
  /// * [String] search:
  ///   Text in the vulnerability ID, an alias, the package, or the version.
  ///
  /// * [int] page:
  ///
  /// * [int] perPage:
  Future<Response> getServiceVulnerabilitiesWithHttpInfo(String uuid, { String? state, String? severity, String? image, String? search, int? page, int? perPage, }) async {
    // ignore: prefer_const_declarations
    final path = r'/services/{uuid}/vulnerabilities'
      .replaceAll('{uuid}', uuid);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (state != null) {
      queryParams.addAll(_queryParams('', 'state', state));
    }
    if (severity != null) {
      queryParams.addAll(_queryParams('', 'severity', severity));
    }
    if (image != null) {
      queryParams.addAll(_queryParams('', 'image', image));
    }
    if (search != null) {
      queryParams.addAll(_queryParams('', 'search', search));
    }
    if (page != null) {
      queryParams.addAll(_queryParams('', 'page', page));
    }
    if (perPage != null) {
      queryParams.addAll(_queryParams('', 'per_page', perPage));
    }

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

  /// Get service vulnerabilities
  ///
  /// Get the security status, the scanned images, and the vulnerabilities of the applications and databases of a service.
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Service UUID
  ///
  /// * [String] state:
  ///   Comma-separated finding states: fixed, no_fix, ignored. All when not sent.
  ///
  /// * [String] severity:
  ///   Comma-separated severities: critical, high, medium, low, unknown.
  ///
  /// * [String] image:
  ///   Only the findings of this scanned image ref.
  ///
  /// * [String] search:
  ///   Text in the vulnerability ID, an alias, the package, or the version.
  ///
  /// * [int] page:
  ///
  /// * [int] perPage:
  Future<ResourceVulnerabilities?> getServiceVulnerabilities(String uuid, { String? state, String? severity, String? image, String? search, int? page, int? perPage, }) async {
    final response = await getServiceVulnerabilitiesWithHttpInfo(uuid,  state: state, severity: severity, image: image, search: search, page: page, perPage: perPage, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ResourceVulnerabilities',) as ResourceVulnerabilities;
    
    }
    return null;
  }

  /// List vulnerabilities
  ///
  /// List the applications, services, and databases of the authenticated team with their stored security status from image scanning.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] status:
  ///   Comma-separated statuses to return.
  Future<Response> listVulnerabilitiesWithHttpInfo({ String? status, }) async {
    // ignore: prefer_const_declarations
    final path = r'/vulnerabilities';

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (status != null) {
      queryParams.addAll(_queryParams('', 'status', status));
    }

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

  /// List vulnerabilities
  ///
  /// List the applications, services, and databases of the authenticated team with their stored security status from image scanning.
  ///
  /// Parameters:
  ///
  /// * [String] status:
  ///   Comma-separated statuses to return.
  Future<ListVulnerabilities200Response?> listVulnerabilities({ String? status, }) async {
    final response = await listVulnerabilitiesWithHttpInfo( status: status, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ListVulnerabilities200Response',) as ListVulnerabilities200Response;
    
    }
    return null;
  }
}

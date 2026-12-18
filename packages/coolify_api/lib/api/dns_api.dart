//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class DNSApi {
  DNSApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Create Application DNS Record
  ///
  /// Create a DNS record at Cloudflare that points a domain of the application to its server. An existing record with the same address is adopted.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Application UUID.
  ///
  /// * [CreateDnsRecordRequest] createDnsRecordRequest (required):
  Future<Response> createApplicationDnsRecordWithHttpInfo(String uuid, CreateDnsRecordRequest createDnsRecordRequest,) async {
    // ignore: prefer_const_declarations
    final path = r'/applications/{uuid}/dns'
      .replaceAll('{uuid}', uuid);

    // ignore: prefer_final_locals
    Object? postBody = createDnsRecordRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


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

  /// Create Application DNS Record
  ///
  /// Create a DNS record at Cloudflare that points a domain of the application to its server. An existing record with the same address is adopted.
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Application UUID.
  ///
  /// * [CreateDnsRecordRequest] createDnsRecordRequest (required):
  Future<CreateApplicationDnsRecord201Response?> createApplicationDnsRecord(String uuid, CreateDnsRecordRequest createDnsRecordRequest,) async {
    final response = await createApplicationDnsRecordWithHttpInfo(uuid, createDnsRecordRequest,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CreateApplicationDnsRecord201Response',) as CreateApplicationDnsRecord201Response;
    
    }
    return null;
  }

  /// Create Service DNS Record
  ///
  /// Create a DNS record at Cloudflare that points a domain of the service to its server. An existing record with the same address is adopted.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Service UUID.
  ///
  /// * [CreateDnsRecordRequest] createDnsRecordRequest (required):
  Future<Response> createServiceDnsRecordWithHttpInfo(String uuid, CreateDnsRecordRequest createDnsRecordRequest,) async {
    // ignore: prefer_const_declarations
    final path = r'/services/{uuid}/dns'
      .replaceAll('{uuid}', uuid);

    // ignore: prefer_final_locals
    Object? postBody = createDnsRecordRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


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

  /// Create Service DNS Record
  ///
  /// Create a DNS record at Cloudflare that points a domain of the service to its server. An existing record with the same address is adopted.
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Service UUID.
  ///
  /// * [CreateDnsRecordRequest] createDnsRecordRequest (required):
  Future<CreateApplicationDnsRecord201Response?> createServiceDnsRecord(String uuid, CreateDnsRecordRequest createDnsRecordRequest,) async {
    final response = await createServiceDnsRecordWithHttpInfo(uuid, createDnsRecordRequest,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CreateApplicationDnsRecord201Response',) as CreateApplicationDnsRecord201Response;
    
    }
    return null;
  }

  /// Get Application DNS
  ///
  /// DNS providers and managed DNS records for the domains of an application.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Application UUID.
  Future<Response> getApplicationDnsWithHttpInfo(String uuid,) async {
    // ignore: prefer_const_declarations
    final path = r'/applications/{uuid}/dns'
      .replaceAll('{uuid}', uuid);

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

  /// Get Application DNS
  ///
  /// DNS providers and managed DNS records for the domains of an application.
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Application UUID.
  Future<ResourceDnsStatus?> getApplicationDns(String uuid,) async {
    final response = await getApplicationDnsWithHttpInfo(uuid,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ResourceDnsStatus',) as ResourceDnsStatus;
    
    }
    return null;
  }

  /// Get Service DNS
  ///
  /// DNS providers and managed DNS records for the domains of a service.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Service UUID.
  Future<Response> getServiceDnsWithHttpInfo(String uuid,) async {
    // ignore: prefer_const_declarations
    final path = r'/services/{uuid}/dns'
      .replaceAll('{uuid}', uuid);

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

  /// Get Service DNS
  ///
  /// DNS providers and managed DNS records for the domains of a service.
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Service UUID.
  Future<ResourceDnsStatus?> getServiceDns(String uuid,) async {
    final response = await getServiceDnsWithHttpInfo(uuid,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ResourceDnsStatus',) as ResourceDnsStatus;
    
    }
    return null;
  }

  /// List DNS Zones
  ///
  /// List the DNS zones that the Cloudflare tokens of the team can access. Requires admin or owner.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listDnsZonesWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/dns/zones';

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

  /// List DNS Zones
  ///
  /// List the DNS zones that the Cloudflare tokens of the team can access. Requires admin or owner.
  Future<List<ListDnsZones200ResponseInner>?> listDnsZones() async {
    final response = await listDnsZonesWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<ListDnsZones200ResponseInner>') as List)
        .cast<ListDnsZones200ResponseInner>()
        .toList(growable: false);

    }
    return null;
  }

  /// Release Application DNS Record
  ///
  /// Release the managed DNS record of a hostname that the application no longer uses. Coolify deletes the record at Cloudflare only when it created the record, the record did not change, and no other resource uses the hostname. Removing a domain through the API already queues this release; use this endpoint to retry it or to keep the record.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Application UUID.
  ///
  /// * [String] hostname (required):
  ///   Hostname of the record.
  ///
  /// * [bool] deleteRecord:
  ///   Delete the record at Cloudflare. Default: true.
  Future<Response> releaseApplicationDnsRecordWithHttpInfo(String uuid, String hostname, { bool? deleteRecord, }) async {
    // ignore: prefer_const_declarations
    final path = r'/applications/{uuid}/dns/{hostname}'
      .replaceAll('{uuid}', uuid)
      .replaceAll('{hostname}', hostname);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (deleteRecord != null) {
      queryParams.addAll(_queryParams('', 'delete_record', deleteRecord));
    }

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Release Application DNS Record
  ///
  /// Release the managed DNS record of a hostname that the application no longer uses. Coolify deletes the record at Cloudflare only when it created the record, the record did not change, and no other resource uses the hostname. Removing a domain through the API already queues this release; use this endpoint to retry it or to keep the record.
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Application UUID.
  ///
  /// * [String] hostname (required):
  ///   Hostname of the record.
  ///
  /// * [bool] deleteRecord:
  ///   Delete the record at Cloudflare. Default: true.
  Future<ReleaseApplicationDnsRecord200Response?> releaseApplicationDnsRecord(String uuid, String hostname, { bool? deleteRecord, }) async {
    final response = await releaseApplicationDnsRecordWithHttpInfo(uuid, hostname,  deleteRecord: deleteRecord, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReleaseApplicationDnsRecord200Response',) as ReleaseApplicationDnsRecord200Response;
    
    }
    return null;
  }

  /// Release Service DNS Record
  ///
  /// Release the managed DNS record of a hostname that the service no longer uses. Coolify deletes the record at Cloudflare only when it created the record, the record did not change, and no other resource uses the hostname. Removing a domain through the API already queues this release; use this endpoint to retry it or to keep the record.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Service UUID.
  ///
  /// * [String] hostname (required):
  ///   Hostname of the record.
  ///
  /// * [bool] deleteRecord:
  ///   Delete the record at Cloudflare. Default: true.
  Future<Response> releaseServiceDnsRecordWithHttpInfo(String uuid, String hostname, { bool? deleteRecord, }) async {
    // ignore: prefer_const_declarations
    final path = r'/services/{uuid}/dns/{hostname}'
      .replaceAll('{uuid}', uuid)
      .replaceAll('{hostname}', hostname);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    if (deleteRecord != null) {
      queryParams.addAll(_queryParams('', 'delete_record', deleteRecord));
    }

    const contentTypes = <String>[];


    return apiClient.invokeAPI(
      path,
      'DELETE',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Release Service DNS Record
  ///
  /// Release the managed DNS record of a hostname that the service no longer uses. Coolify deletes the record at Cloudflare only when it created the record, the record did not change, and no other resource uses the hostname. Removing a domain through the API already queues this release; use this endpoint to retry it or to keep the record.
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Service UUID.
  ///
  /// * [String] hostname (required):
  ///   Hostname of the record.
  ///
  /// * [bool] deleteRecord:
  ///   Delete the record at Cloudflare. Default: true.
  Future<ReleaseApplicationDnsRecord200Response?> releaseServiceDnsRecord(String uuid, String hostname, { bool? deleteRecord, }) async {
    final response = await releaseServiceDnsRecordWithHttpInfo(uuid, hostname,  deleteRecord: deleteRecord, );
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ReleaseApplicationDnsRecord200Response',) as ReleaseApplicationDnsRecord200Response;
    
    }
    return null;
  }

  /// Replace Application DNS Record
  ///
  /// Point the conflicting record from a 409 create response to the server of the application.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Application UUID.
  ///
  /// * [ReplaceDnsRecordRequest] replaceDnsRecordRequest (required):
  Future<Response> replaceApplicationDnsRecordWithHttpInfo(String uuid, ReplaceDnsRecordRequest replaceDnsRecordRequest,) async {
    // ignore: prefer_const_declarations
    final path = r'/applications/{uuid}/dns/replace'
      .replaceAll('{uuid}', uuid);

    // ignore: prefer_final_locals
    Object? postBody = replaceDnsRecordRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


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

  /// Replace Application DNS Record
  ///
  /// Point the conflicting record from a 409 create response to the server of the application.
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Application UUID.
  ///
  /// * [ReplaceDnsRecordRequest] replaceDnsRecordRequest (required):
  Future<CreateApplicationDnsRecord201Response?> replaceApplicationDnsRecord(String uuid, ReplaceDnsRecordRequest replaceDnsRecordRequest,) async {
    final response = await replaceApplicationDnsRecordWithHttpInfo(uuid, replaceDnsRecordRequest,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CreateApplicationDnsRecord201Response',) as CreateApplicationDnsRecord201Response;
    
    }
    return null;
  }

  /// Replace Service DNS Record
  ///
  /// Point the conflicting record from a 409 create response to the server of the service.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Service UUID.
  ///
  /// * [ReplaceDnsRecordRequest] replaceDnsRecordRequest (required):
  Future<Response> replaceServiceDnsRecordWithHttpInfo(String uuid, ReplaceDnsRecordRequest replaceDnsRecordRequest,) async {
    // ignore: prefer_const_declarations
    final path = r'/services/{uuid}/dns/replace'
      .replaceAll('{uuid}', uuid);

    // ignore: prefer_final_locals
    Object? postBody = replaceDnsRecordRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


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

  /// Replace Service DNS Record
  ///
  /// Point the conflicting record from a 409 create response to the server of the service.
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Service UUID.
  ///
  /// * [ReplaceDnsRecordRequest] replaceDnsRecordRequest (required):
  Future<CreateApplicationDnsRecord201Response?> replaceServiceDnsRecord(String uuid, ReplaceDnsRecordRequest replaceDnsRecordRequest,) async {
    final response = await replaceServiceDnsRecordWithHttpInfo(uuid, replaceDnsRecordRequest,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CreateApplicationDnsRecord201Response',) as CreateApplicationDnsRecord201Response;
    
    }
    return null;
  }
}

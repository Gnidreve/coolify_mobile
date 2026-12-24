//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class IntegrationTokensApi {
  IntegrationTokensApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Create Integration Token
  ///
  /// Create and validate a Cloudflare, Doppler, Infisical, or Vault integration token. A Cloudflare token also gets its DNS zones; it is not stored when the zones cannot be read. Requires admin or owner.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [CreateSecretManagerIntegrationTokenRequest] createSecretManagerIntegrationTokenRequest (required):
  Future<Response> createSecretManagerIntegrationTokenWithHttpInfo(CreateSecretManagerIntegrationTokenRequest createSecretManagerIntegrationTokenRequest,) async {
    // ignore: prefer_const_declarations
    final path = r'/security/integration-tokens';

    // ignore: prefer_final_locals
    Object? postBody = createSecretManagerIntegrationTokenRequest;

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

  /// Create Integration Token
  ///
  /// Create and validate a Cloudflare, Doppler, Infisical, or Vault integration token. A Cloudflare token also gets its DNS zones; it is not stored when the zones cannot be read. Requires admin or owner.
  ///
  /// Parameters:
  ///
  /// * [CreateSecretManagerIntegrationTokenRequest] createSecretManagerIntegrationTokenRequest (required):
  Future<CreatePublicApplication201Response?> createSecretManagerIntegrationToken(CreateSecretManagerIntegrationTokenRequest createSecretManagerIntegrationTokenRequest,) async {
    final response = await createSecretManagerIntegrationTokenWithHttpInfo(createSecretManagerIntegrationTokenRequest,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'CreatePublicApplication201Response',) as CreatePublicApplication201Response;
    
    }
    return null;
  }

  /// Delete Integration Token
  ///
  /// Delete an integration token. A token that a resource uses as secret manager source, or that manages DNS records, cannot be deleted. Requires admin or owner.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Integration token UUID.
  Future<Response> deleteIntegrationTokenByUuidWithHttpInfo(String uuid,) async {
    // ignore: prefer_const_declarations
    final path = r'/security/integration-tokens/{uuid}'
      .replaceAll('{uuid}', uuid);

    // ignore: prefer_final_locals
    Object? postBody;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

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

  /// Delete Integration Token
  ///
  /// Delete an integration token. A token that a resource uses as secret manager source, or that manages DNS records, cannot be deleted. Requires admin or owner.
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Integration token UUID.
  Future<DeletePreviewDeploymentByPullRequestId200Response?> deleteIntegrationTokenByUuid(String uuid,) async {
    final response = await deleteIntegrationTokenByUuidWithHttpInfo(uuid,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'DeletePreviewDeploymentByPullRequestId200Response',) as DeletePreviewDeploymentByPullRequestId200Response;
    
    }
    return null;
  }

  /// Get Integration Token
  ///
  /// Get an integration token of the team by UUID. Requires admin or owner.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Integration token UUID.
  Future<Response> getIntegrationTokenByUuidWithHttpInfo(String uuid,) async {
    // ignore: prefer_const_declarations
    final path = r'/security/integration-tokens/{uuid}'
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

  /// Get Integration Token
  ///
  /// Get an integration token of the team by UUID. Requires admin or owner.
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Integration token UUID.
  Future<IntegrationToken?> getIntegrationTokenByUuid(String uuid,) async {
    final response = await getIntegrationTokenByUuidWithHttpInfo(uuid,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'IntegrationToken',) as IntegrationToken;
    
    }
    return null;
  }

  /// List Integration Tokens
  ///
  /// List the integration tokens (Cloudflare, Doppler, Infisical, Vault) of the team. Requires admin or owner.
  ///
  /// Note: This method returns the HTTP [Response].
  Future<Response> listIntegrationTokensWithHttpInfo() async {
    // ignore: prefer_const_declarations
    final path = r'/security/integration-tokens';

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

  /// List Integration Tokens
  ///
  /// List the integration tokens (Cloudflare, Doppler, Infisical, Vault) of the team. Requires admin or owner.
  Future<List<IntegrationToken>?> listIntegrationTokens() async {
    final response = await listIntegrationTokensWithHttpInfo();
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      final responseBody = await _decodeBodyBytes(response);
      return (await apiClient.deserializeAsync(responseBody, 'List<IntegrationToken>') as List)
        .cast<IntegrationToken>()
        .toList(growable: false);

    }
    return null;
  }

  /// Sync Cloudflare Zones
  ///
  /// Read the DNS zones that a Cloudflare token can access again. Requires admin or owner.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Integration token UUID.
  Future<Response> syncIntegrationTokenZonesWithHttpInfo(String uuid,) async {
    // ignore: prefer_const_declarations
    final path = r'/security/integration-tokens/{uuid}/sync-zones'
      .replaceAll('{uuid}', uuid);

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

  /// Sync Cloudflare Zones
  ///
  /// Read the DNS zones that a Cloudflare token can access again. Requires admin or owner.
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Integration token UUID.
  Future<SyncIntegrationTokenZones200Response?> syncIntegrationTokenZones(String uuid,) async {
    final response = await syncIntegrationTokenZonesWithHttpInfo(uuid,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SyncIntegrationTokenZones200Response',) as SyncIntegrationTokenZones200Response;
    
    }
    return null;
  }

  /// Update Integration Token
  ///
  /// Rename an integration token, rotate its secret, or change its capabilities and settings. Omitted fields keep their value. The provider checks the token again when the secret, the capabilities, or the settings change. Requires admin or owner.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Integration token UUID.
  ///
  /// * [UpdateIntegrationTokenByUuidRequest] updateIntegrationTokenByUuidRequest (required):
  Future<Response> updateIntegrationTokenByUuidWithHttpInfo(String uuid, UpdateIntegrationTokenByUuidRequest updateIntegrationTokenByUuidRequest,) async {
    // ignore: prefer_const_declarations
    final path = r'/security/integration-tokens/{uuid}'
      .replaceAll('{uuid}', uuid);

    // ignore: prefer_final_locals
    Object? postBody = updateIntegrationTokenByUuidRequest;

    final queryParams = <QueryParam>[];
    final headerParams = <String, String>{};
    final formParams = <String, String>{};

    const contentTypes = <String>['application/json'];


    return apiClient.invokeAPI(
      path,
      'PATCH',
      queryParams,
      postBody,
      headerParams,
      formParams,
      contentTypes.isEmpty ? null : contentTypes.first,
    );
  }

  /// Update Integration Token
  ///
  /// Rename an integration token, rotate its secret, or change its capabilities and settings. Omitted fields keep their value. The provider checks the token again when the secret, the capabilities, or the settings change. Requires admin or owner.
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///   Integration token UUID.
  ///
  /// * [UpdateIntegrationTokenByUuidRequest] updateIntegrationTokenByUuidRequest (required):
  Future<IntegrationToken?> updateIntegrationTokenByUuid(String uuid, UpdateIntegrationTokenByUuidRequest updateIntegrationTokenByUuidRequest,) async {
    final response = await updateIntegrationTokenByUuidWithHttpInfo(uuid, updateIntegrationTokenByUuidRequest,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'IntegrationToken',) as IntegrationToken;
    
    }
    return null;
  }
}

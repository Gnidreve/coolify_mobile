//
// AUTO-GENERATED FILE, DO NOT MODIFY!
//
// @dart=2.18

// ignore_for_file: unused_element, unused_import
// ignore_for_file: always_put_required_named_parameters_first
// ignore_for_file: constant_identifier_names
// ignore_for_file: lines_longer_than_80_chars

part of openapi.api;


class SecretManagersApi {
  SecretManagersApi([ApiClient? apiClient]) : apiClient = apiClient ?? defaultApiClient;

  final ApiClient apiClient;

  /// Add Secret Manager Reference
  ///
  /// Add a {{vault.KEY}} environment variable for one key of the linked source.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] resourceType (required):
  ///   Resource type.
  ///
  /// * [String] uuid (required):
  ///   Resource UUID.
  ///
  /// * [AddSecretManagerReferenceRequest] addSecretManagerReferenceRequest (required):
  Future<Response> addSecretManagerReferenceWithHttpInfo(String resourceType, String uuid, AddSecretManagerReferenceRequest addSecretManagerReferenceRequest,) async {
    // ignore: prefer_const_declarations
    final path = r'/{resource_type}/{uuid}/secret-manager/references'
      .replaceAll('{resource_type}', resourceType)
      .replaceAll('{uuid}', uuid);

    // ignore: prefer_final_locals
    Object? postBody = addSecretManagerReferenceRequest;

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

  /// Add Secret Manager Reference
  ///
  /// Add a {{vault.KEY}} environment variable for one key of the linked source.
  ///
  /// Parameters:
  ///
  /// * [String] resourceType (required):
  ///   Resource type.
  ///
  /// * [String] uuid (required):
  ///   Resource UUID.
  ///
  /// * [AddSecretManagerReferenceRequest] addSecretManagerReferenceRequest (required):
  Future<void> addSecretManagerReference(String resourceType, String uuid, AddSecretManagerReferenceRequest addSecretManagerReferenceRequest,) async {
    final response = await addSecretManagerReferenceWithHttpInfo(resourceType, uuid, addSecretManagerReferenceRequest,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Configure Application Secret Manager
  ///
  /// Configure the secret manager source used by an application. Same as Set Secret Manager Source with resource_type applications.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///
  /// * [ConfigureApplicationSecretManagerRequest] configureApplicationSecretManagerRequest (required):
  Future<Response> configureApplicationSecretManagerWithHttpInfo(String uuid, ConfigureApplicationSecretManagerRequest configureApplicationSecretManagerRequest,) async {
    // ignore: prefer_const_declarations
    final path = r'/applications/{uuid}/secret-manager'
      .replaceAll('{uuid}', uuid);

    // ignore: prefer_final_locals
    Object? postBody = configureApplicationSecretManagerRequest;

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

  /// Configure Application Secret Manager
  ///
  /// Configure the secret manager source used by an application. Same as Set Secret Manager Source with resource_type applications.
  ///
  /// Parameters:
  ///
  /// * [String] uuid (required):
  ///
  /// * [ConfigureApplicationSecretManagerRequest] configureApplicationSecretManagerRequest (required):
  Future<void> configureApplicationSecretManager(String uuid, ConfigureApplicationSecretManagerRequest configureApplicationSecretManagerRequest,) async {
    final response = await configureApplicationSecretManagerWithHttpInfo(uuid, configureApplicationSecretManagerRequest,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Get Secret Manager Source
  ///
  /// The secret manager source of an application, service, or database, and the secret manager tokens of its team that can be linked.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] resourceType (required):
  ///   Resource type.
  ///
  /// * [String] uuid (required):
  ///   Resource UUID.
  Future<Response> getSecretManagerSourceWithHttpInfo(String resourceType, String uuid,) async {
    // ignore: prefer_const_declarations
    final path = r'/{resource_type}/{uuid}/secret-manager'
      .replaceAll('{resource_type}', resourceType)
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

  /// Get Secret Manager Source
  ///
  /// The secret manager source of an application, service, or database, and the secret manager tokens of its team that can be linked.
  ///
  /// Parameters:
  ///
  /// * [String] resourceType (required):
  ///   Resource type.
  ///
  /// * [String] uuid (required):
  ///   Resource UUID.
  Future<SecretManagerSource?> getSecretManagerSource(String resourceType, String uuid,) async {
    final response = await getSecretManagerSourceWithHttpInfo(resourceType, uuid,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'SecretManagerSource',) as SecretManagerSource;
    
    }
    return null;
  }

  /// Import Secret Manager References
  ///
  /// Add a {{vault.KEY}} environment variable for every key of the linked source that has no variable yet. Keys that are not valid variable names are skipped.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] resourceType (required):
  ///   Resource type.
  ///
  /// * [String] uuid (required):
  ///   Resource UUID.
  Future<Response> importSecretManagerReferencesWithHttpInfo(String resourceType, String uuid,) async {
    // ignore: prefer_const_declarations
    final path = r'/{resource_type}/{uuid}/secret-manager/import'
      .replaceAll('{resource_type}', resourceType)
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

  /// Import Secret Manager References
  ///
  /// Add a {{vault.KEY}} environment variable for every key of the linked source that has no variable yet. Keys that are not valid variable names are skipped.
  ///
  /// Parameters:
  ///
  /// * [String] resourceType (required):
  ///   Resource type.
  ///
  /// * [String] uuid (required):
  ///   Resource UUID.
  Future<ImportSecretManagerReferences200Response?> importSecretManagerReferences(String resourceType, String uuid,) async {
    final response = await importSecretManagerReferencesWithHttpInfo(resourceType, uuid,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ImportSecretManagerReferences200Response',) as ImportSecretManagerReferences200Response;
    
    }
    return null;
  }

  /// List Secret Manager Keys
  ///
  /// Key names of the secrets in the linked source. Values are never returned. Requires write access, like the resource page, because the stored secret is sent to the secret manager.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] resourceType (required):
  ///   Resource type.
  ///
  /// * [String] uuid (required):
  ///   Resource UUID.
  Future<Response> listSecretManagerKeysWithHttpInfo(String resourceType, String uuid,) async {
    // ignore: prefer_const_declarations
    final path = r'/{resource_type}/{uuid}/secret-manager/keys'
      .replaceAll('{resource_type}', resourceType)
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

  /// List Secret Manager Keys
  ///
  /// Key names of the secrets in the linked source. Values are never returned. Requires write access, like the resource page, because the stored secret is sent to the secret manager.
  ///
  /// Parameters:
  ///
  /// * [String] resourceType (required):
  ///   Resource type.
  ///
  /// * [String] uuid (required):
  ///   Resource UUID.
  Future<ListSecretManagerKeys200Response?> listSecretManagerKeys(String resourceType, String uuid,) async {
    final response = await listSecretManagerKeysWithHttpInfo(resourceType, uuid,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
    // When a remote server returns no body with a status of 204, we shall not decode it.
    // At the time of writing this, `dart:convert` will throw an "Unexpected end of input"
    // FormatException when trying to decode an empty string.
    if (response.body.isNotEmpty && response.statusCode != HttpStatus.noContent) {
      return await apiClient.deserializeAsync(await _decodeBodyBytes(response), 'ListSecretManagerKeys200Response',) as ListSecretManagerKeys200Response;
    
    }
    return null;
  }

  /// Remove Secret Manager Source
  ///
  /// Remove the secret manager source. Existing {{vault.*}} variables stay and fail the next deployment until they are removed.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] resourceType (required):
  ///   Resource type.
  ///
  /// * [String] uuid (required):
  ///   Resource UUID.
  Future<Response> removeSecretManagerSourceWithHttpInfo(String resourceType, String uuid,) async {
    // ignore: prefer_const_declarations
    final path = r'/{resource_type}/{uuid}/secret-manager'
      .replaceAll('{resource_type}', resourceType)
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

  /// Remove Secret Manager Source
  ///
  /// Remove the secret manager source. Existing {{vault.*}} variables stay and fail the next deployment until they are removed.
  ///
  /// Parameters:
  ///
  /// * [String] resourceType (required):
  ///   Resource type.
  ///
  /// * [String] uuid (required):
  ///   Resource UUID.
  Future<void> removeSecretManagerSource(String resourceType, String uuid,) async {
    final response = await removeSecretManagerSourceWithHttpInfo(resourceType, uuid,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }

  /// Set Secret Manager Source
  ///
  /// Link a secret manager token of the team to an application, service, or database, or change the token or settings of the link. References resolve at the next deployment.
  ///
  /// Note: This method returns the HTTP [Response].
  ///
  /// Parameters:
  ///
  /// * [String] resourceType (required):
  ///   Resource type.
  ///
  /// * [String] uuid (required):
  ///   Resource UUID.
  ///
  /// * [SetSecretManagerSourceRequest] setSecretManagerSourceRequest (required):
  Future<Response> setSecretManagerSourceWithHttpInfo(String resourceType, String uuid, SetSecretManagerSourceRequest setSecretManagerSourceRequest,) async {
    // ignore: prefer_const_declarations
    final path = r'/{resource_type}/{uuid}/secret-manager'
      .replaceAll('{resource_type}', resourceType)
      .replaceAll('{uuid}', uuid);

    // ignore: prefer_final_locals
    Object? postBody = setSecretManagerSourceRequest;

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

  /// Set Secret Manager Source
  ///
  /// Link a secret manager token of the team to an application, service, or database, or change the token or settings of the link. References resolve at the next deployment.
  ///
  /// Parameters:
  ///
  /// * [String] resourceType (required):
  ///   Resource type.
  ///
  /// * [String] uuid (required):
  ///   Resource UUID.
  ///
  /// * [SetSecretManagerSourceRequest] setSecretManagerSourceRequest (required):
  Future<void> setSecretManagerSource(String resourceType, String uuid, SetSecretManagerSourceRequest setSecretManagerSourceRequest,) async {
    final response = await setSecretManagerSourceWithHttpInfo(resourceType, uuid, setSecretManagerSourceRequest,);
    if (response.statusCode >= HttpStatus.badRequest) {
      throw ApiException(response.statusCode, await _decodeBodyBytes(response));
    }
  }
}

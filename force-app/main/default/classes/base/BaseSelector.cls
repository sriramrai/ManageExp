public abstract class BaseSelector {
  public static List<SObject> executeQuery(
    String objectName,
    Set<String> fields,
    String condition,
    Map<String, Object> bindValues
  ) {
    return executeQuery(objectName, fields, condition, bindValues, null);
  }

  public static List<SObject> executeQuery(
    String objectName,
    Set<String> fields,
    String condition,
    Map<String, Object> bindValues,
    String orderBy
  ) {
    String query =
      'SELECT ' +
      String.join(fields, ', ') +
      ' FROM ' +
      objectName;

    if (String.isNotBlank(condition)) {
      query += ' WHERE ' + condition;
    }

    if (String.isNotBlank(orderBy)) {
      query += ' ORDER BY ' + orderBy;
    }

    return Database.queryWithBinds(
      query,
      bindValues == null ? new Map<String, Object>() : bindValues,
      AccessLevel.USER_MODE
    );
  }
}

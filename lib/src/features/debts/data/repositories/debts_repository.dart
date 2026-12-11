import 'package:dailycash/src/core/network/app_exceptions.dart';
import 'package:dailycash/src/features/debts/data/datasources/debts_remote_datasource.dart';
import 'package:dailycash/src/features/debts/data/models/debt_models.dart';
import 'package:dailycash/src/features/debts/data/models/debt_requests.dart';

class DebtsRepository {
  const DebtsRepository({required this.datasource});

  final DebtsRemoteDatasource datasource;

  Future<DebtListResponse> getDebts({
    String? direction,
    String? status,
  }) async {
    try {
      return await datasource.getDebts(
        direction: direction,
        status: status,
      );
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<DebtModel> createDebt(CreateDebtRequest request) async {
    try {
      return await datasource.createDebt(request);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<DebtModel> recordRepayment(
    String id,
    RecordRepaymentRequest request,
  ) async {
    try {
      return await datasource.recordRepayment(id, request);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<DebtModel> updateDebt(String id, UpdateDebtRequest request) async {
    try {
      return await datasource.updateDebt(id, request);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<DebtModel> writeOff(String id) async {
    try {
      return await datasource.writeOff(id);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }

  Future<void> deleteDebt(String id) async {
    try {
      await datasource.deleteDebt(id);
    } on AppException {
      rethrow;
    } catch (e) {
      throw AppException(message: e.toString());
    }
  }
}

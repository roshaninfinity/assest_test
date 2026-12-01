import 'inspection_entity.dart';

abstract class InspectionRepository {
  Future<List<InspectionTemplate>> fetchTemplates();
  Future<List<InspectionResponse>> fetchResponses();
  Future<InspectionResponse> submitResponse(InspectionResponse response);
}

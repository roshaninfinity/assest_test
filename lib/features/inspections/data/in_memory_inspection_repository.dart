import '../../../core/data/demo_seed.dart';
import '../domain/inspection_entity.dart';
import '../domain/inspection_repository.dart';

class InMemoryInspectionRepository implements InspectionRepository {
  final List<InspectionTemplate> _templates = DemoSeed.buildInspectionTemplates();
  List<InspectionResponse> _responses = DemoSeed.buildInspectionResponses();

  @override
  Future<List<InspectionTemplate>> fetchTemplates() async => List.unmodifiable(_templates);

  @override
  Future<List<InspectionResponse>> fetchResponses() async => List.unmodifiable(_responses);

  @override
  Future<InspectionResponse> submitResponse(InspectionResponse response) async {
    _responses = [response, ..._responses];
    return response;
  }

  void resetToSeed() {
    _responses = DemoSeed.buildInspectionResponses();
  }
}

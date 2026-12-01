# Starter data model (conceptual)

## Asset
- id, assetTag, name, category, manufacturer, model, serialNumber
- facility, building, floor, department, location
- custodian, status, riskClass, criticality
- acquisitionDate, commissioningDate, warrantyEnd, serviceContractEnd
- lastMaintenanceDate, nextMaintenanceDate
- lifecycleEvents[], documents[], workOrders[]

## WorkOrder
- id, assetId, type (preventive/corrective/inspection)
- priority, status, reportedAt, dueAt, assignedTo
- description, resolution, completedAt, verifiedBy
- auditEvents[]

## InspectionTemplate
- id, title, revision, applicableAssetCategories
- questions[] (question, type, required, conditional rule, pass/fail rule)

## InspectionResponse
- templateId, assetId, performedBy, startedAt, completedAt
- answers[], result, generatedWorkOrderId

## EvidenceDocument
- id, title, documentType, fileName, uploadedAt, expiryDate, accessPolicy

## Risk
- probability, consequence, score, mitigation, reviewedAt, reviewer

These are illustrative fields only. Final model and validation must be agreed with clinical engineering, facilities, IT, procurement, finance, risk, quality and compliance stakeholders.

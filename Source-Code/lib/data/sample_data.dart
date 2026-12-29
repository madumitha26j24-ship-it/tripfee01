import '../models/expense.dart';
import '../models/office_location.dart';
import '../models/office_visit.dart';

class SampleData {
  const SampleData._();

  static List<OfficeLocation> offices() => const [
    OfficeLocation(
      id: 'sample_off_mumbai',
      name: 'Mumbai Regional HQ',
      city: 'Mumbai',
      address: 'Bandra Kurla Complex, Tower B',
      defaultDistanceKm: 185,
      defaultTransportMode: TransportMode.flight,
      contactPerson: 'Priya Menon',
      notes: 'Visitor pass at Reception Desk 2',
      isFavorite: true,
    ),
    OfficeLocation(
      id: 'sample_off_bengaluru',
      name: 'Bengaluru Tech Park',
      city: 'Bengaluru',
      address: 'Outer Ring Road, Bellandur',
      defaultDistanceKm: 42,
      defaultTransportMode: TransportMode.cab,
      contactPerson: 'Karthik Nair',
      notes: 'Gate 4 cab drop-off',
      isFavorite: true,
    ),
    OfficeLocation(
      id: 'sample_off_pune',
      name: 'Pune Client Center',
      city: 'Pune',
      address: 'Hinjawadi Phase 2',
      defaultDistanceKm: 150,
      defaultTransportMode: TransportMode.car,
      contactPerson: 'Sneha Kulkarni',
    ),
  ];

  static List<OfficeVisit> visits() {
    final now = DateTime.now();
    return [
      OfficeVisit(
        id: 'sample_v_1',
        officeName: 'Mumbai Regional HQ',
        city: 'Mumbai',
        visitDate: now.subtract(const Duration(days: 12)),
        endDate: now.subtract(const Duration(days: 11)),
        purpose: 'Quarterly architecture review',
        estimatedBudget: 12500,
        distanceKm: 370,
        transportMode: TransportMode.flight,
        status: VisitStatus.completed,
        tags: const ['Client', 'Team Sync'],
        expenses: [
          VisitExpense(
            id: 'sample_e_1',
            title: 'Return Flight',
            category: ExpenseCategory.transport,
            amount: 6800,
            date: now.subtract(const Duration(days: 12)),
            reimbursementStatus: ReimbursementStatus.reimbursed,
            receiptRef: 'FLT-8821',
            paidBy: 'Corporate Card',
          ),
          VisitExpense(
            id: 'sample_e_2',
            title: 'Hotel Stay (1 night)',
            category: ExpenseCategory.lodging,
            amount: 3900,
            date: now.subtract(const Duration(days: 12)),
            reimbursementStatus: ReimbursementStatus.submitted,
            receiptRef: 'HTL-410',
          ),
          VisitExpense(
            id: 'sample_e_3',
            title: 'Team Dinner',
            category: ExpenseCategory.meals,
            amount: 1150,
            date: now.subtract(const Duration(days: 11)),
            reimbursementStatus: ReimbursementStatus.pending,
          ),
        ],
      ),
      OfficeVisit(
        id: 'sample_v_2',
        officeName: 'Pune Client Center',
        city: 'Pune',
        visitDate: now.subtract(const Duration(days: 3)),
        purpose: 'On-site deployment audit',
        estimatedBudget: 4800,
        distanceKm: 300,
        transportMode: TransportMode.car,
        status: VisitStatus.inProgress,
        tags: const ['Audit', 'Site Visit'],
        expenses: [
          VisitExpense(
            id: 'sample_e_4',
            title: 'Highway Fuel',
            category: ExpenseCategory.fuel,
            amount: 2100,
            date: now.subtract(const Duration(days: 3)),
            reimbursementStatus: ReimbursementStatus.pending,
          ),
          VisitExpense(
            id: 'sample_e_5',
            title: 'Expressway Tolls & Parking',
            category: ExpenseCategory.parkingTolls,
            amount: 460,
            date: now.subtract(const Duration(days: 3)),
            reimbursementStatus: ReimbursementStatus.pending,
          ),
        ],
      ),
      OfficeVisit(
        id: 'sample_v_3',
        officeName: 'Bengaluru Tech Park',
        city: 'Bengaluru',
        visitDate: now.add(const Duration(days: 5)),
        purpose: 'Product kickoff & onboarding',
        estimatedBudget: 3500,
        distanceKm: 84,
        transportMode: TransportMode.cab,
        status: VisitStatus.planned,
        tags: const ['Training', 'Client'],
      ),
    ];
  }
}

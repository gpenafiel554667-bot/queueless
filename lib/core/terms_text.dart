class TermsSection {
  const TermsSection(this.title, this.body);
  final String title, body;
}

const termsSections = <TermsSection>[
  TermsSection('1. About QueueLess',
      'QueueLess is a mobile queue management app. Customers join a queue from their phone, and businesses manage that queue. This version is a pilot made for a school project and is provided as is.'),
  TermsSection('2. Business accounts',
      'Only the QueueLess developer creates business accounts. The business owner gives correct business details, keeps the login private, and is responsible for everyone who uses the account. Tell the developer right away if the account may have been shared or stolen.'),
  TermsSection('3. Business responsibilities',
      'Keep the place name, address, and open or closed status accurate. Call numbers fairly in the order shown by the app, including priority customers (senior citizens, persons with disabilities, and pregnant women). Do not use the app for anything unlawful, abusive, or misleading, and do not try to reach another business’s data.'),
  TermsSection('4. Customer data and privacy',
      'Queue records and customer names are personal information protected by the Data Privacy Act of 2012 (RA 10173). The business may use them only to run its queue, and must not copy, share, or sell them. QueueLess collects only what it needs: name, email, and queue records.'),
  TermsSection('5. Availability',
      'QueueLess may be unavailable or change without notice. The business should keep a manual way to serve customers in case the app does not work.'),
  TermsSection('6. Suspension and removal',
      'The developer may suspend or remove a business account that breaks these terms. A business may ask the developer to close its account at any time.'),
  TermsSection('7. Free pilot',
      'QueueLess is free during the pilot. If paid plans are ever offered, they will need a new agreement.'),
  TermsSection('8. Changes to these terms',
      'These terms may be updated. The version number changes, and the business will be told.'),
];
import { LightningElement, wire, track } from 'lwc';
import getNotifications from '@salesforce/apex/NotificationController.getNotifications';

export default class NotificationTable extends LightningElement {
    // Raw full dataset from Apex (for current date range)
    @track data = [];
    // Dataset after applying group/source/status filters
    @track filteredData = [];
    // Currently visible page slice
    @track visibleData = [];

    // Date filters
    startDate;
    endDate;

    // Filters
    selectedGroup = '';
    selectedSource = '';
    selectedStatus = 'ALL'; // ALL | Success | Failure

    // Options for comboboxes (static as requested)
    groupOptions = [
        { label: 'All', value: '' },
        { label: 'Group A', value: 'Group A' },
        { label: 'Group B', value: 'Group B' },
        { label: 'Group C', value: 'Group C' }
    ];
    sourceOptions = [
        { label: 'All', value: '' },
        { label: 'Email', value: 'Email' },
        { label: 'Web', value: 'Web' },
        { label: 'Case', value: 'Case' }
    ];

    // Status counts
    successCount = 0;
    failureCount = 0;

    // Pagination
    pageSize = 10;
    currentPage = 1;
    totalPages = 0;

    // Columns
    columns = [
        { label: 'Name', fieldName: 'Name' },
        { label: 'Status', fieldName: 'status__c' },
        { label: 'Source', fieldName: 'source__c' },
        { label: 'Group', fieldName: 'groupName' }
    ];

    // Default load (Today)
    connectedCallback() {
        this.setToday();
    }

    // TODAY
    setToday() {
        const today = new Date().toISOString().split('T')[0];
        this.startDate = today;
        this.endDate = today;
    }

    handleToday() {
        this.setToday();
    }

    // LAST 7 DAYS
    handleLast7() {
        const today = new Date();
        const past = new Date();
        past.setDate(today.getDate() - 7);

        this.startDate = past.toISOString().split('T')[0];
        this.endDate = today.toISOString().split('T')[0];
    }

    // FETCH DATA
    @wire(getNotifications, { startDate: '$startDate', endDate: '$endDate' })
    wiredNotifications({ data, error }) {
        if (data) {
            // Normalize rows and compute group name
            this.data = data.map(row => ({
                ...row,
                groupName: row.Group__r ? row.Group__r.Name : ''
            }));

            // Using static options for Group/Source as requested; just apply filters
            this.applyAllFilters();

        } else if (error) {
            // eslint-disable-next-line no-console
            console.error(error);
            this.data = [];
            this.filteredData = [];
            this.visibleData = [];
            this.successCount = 0;
            this.failureCount = 0;
            this.totalPages = 0;
            this.currentPage = 1;
        }
    }

    // Static options are defined above; no dynamic option building required

    // Filter pipeline: group -> source -> status, then counts and pagination
    applyAllFilters() {
        let rows = [...this.data];

        if (this.selectedGroup) {
            rows = rows.filter(r => r.groupName === this.selectedGroup);
        }
        if (this.selectedSource) {
            rows = rows.filter(r => r.source__c === this.selectedSource);
        }

        // Recompute counts on the group+source subset
        this.successCount = rows.filter(r => (r.status__c || '').toLowerCase() === 'success').length;
        this.failureCount = rows.filter(r => (r.status__c || '').toLowerCase() === 'failure').length;

        // Apply status view filter
        if (this.selectedStatus === 'Success') {
            rows = rows.filter(r => (r.status__c || '').toLowerCase() === 'success');
        } else if (this.selectedStatus === 'Failure') {
            rows = rows.filter(r => (r.status__c || '').toLowerCase() === 'failure');
        }

        this.filteredData = rows;

        // Reset pagination on each filter change
        this.totalPages = Math.max(1, Math.ceil(this.filteredData.length / this.pageSize));
        this.currentPage = 1;
        this.updatePageData();
    }

    // Combobox handlers
    handleGroupChange(event) {
        this.selectedGroup = event.detail.value || '';
        this.applyAllFilters();
    }

    handleSourceChange(event) {
        this.selectedSource = event.detail.value || '';
        this.applyAllFilters();
    }

    // Status button handlers
    handleFilterSuccess() {
        this.selectedStatus = 'Success';
        this.applyAllFilters();
    }
    handleFilterFailure() {
        this.selectedStatus = 'Failure';
        this.applyAllFilters();
    }
    handleFilterAll() {
        this.selectedStatus = 'ALL';
        this.applyAllFilters();
    }

    // Button labels and variants
    get successButtonLabel() {
        return `Success (${this.successCount})`;
    }
    get failureButtonLabel() {
        return `Failure (${this.failureCount})`;
    }
    get allButtonLabel() {
        return `All (${this.filteredBaseCount})`;
    }
    // Base count before applying status filter (group+source only)
    get filteredBaseCount() {
        let rows = [...this.data];
        if (this.selectedGroup) rows = rows.filter(r => r.groupName === this.selectedGroup);
        if (this.selectedSource) rows = rows.filter(r => r.source__c === this.selectedSource);
        return rows.length;
    }

    // Visual emphasis for selected status
    get successButtonVariant() {
        return this.selectedStatus === 'Success' ? 'brand' : 'neutral';
    }
    get failureButtonVariant() {
        return this.selectedStatus === 'Failure' ? 'brand' : 'neutral';
    }
    get allButtonVariant() {
        return this.selectedStatus === 'ALL' ? 'brand' : 'neutral';
    }

    // PAGINATION
    updatePageData() {
        const start = (this.currentPage - 1) * this.pageSize;
        const end = start + this.pageSize;
        this.visibleData = this.filteredData.slice(start, end);
    }

    handleNext() {
        if (this.currentPage < this.totalPages) {
            this.currentPage++;
            this.updatePageData();
        }
    }

    handlePrevious() {
        if (this.currentPage > 1) {
            this.currentPage--;
            this.updatePageData();
        }
    }

    // BUTTON DISABLE
    get disablePrevious() {
        return this.currentPage === 1;
    }

    get disableNext() {
        return this.currentPage === this.totalPages || this.filteredData.length === 0;
    }
}

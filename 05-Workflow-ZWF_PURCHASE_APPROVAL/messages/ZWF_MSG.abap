*&---------------------------------------------------------------------*
*& Message Class: ZWF_MSG
*& Description: Messages for Purchase Approval Workflow
*& Legacy ECC Pattern: Centralized message handling
*&---------------------------------------------------------------------*

MESSAGE_CLASS ZWF_MSG.

*&---------------------------------------------------------------------*
*& Error Messages (E)
*&---------------------------------------------------------------------*
MESSAGE E001: 'Purchase Order & not found in system'.
MESSAGE E002: 'No items found for Purchase Order &'.
MESSAGE E003: 'Workflow initialization failed for PO &'.
MESSAGE E004: 'Approval process failed: &'.
MESSAGE E005: 'Invalid approver for approval level &'.
MESSAGE E006: 'Purchase Order & is already approved'.
MESSAGE E007: 'Purchase Order & is blocked for approval'.
MESSAGE E008: 'Escalation failed - no higher approver found'.
MESSAGE E009: 'Workflow deadline exceeded for PO &'.
MESSAGE E010: 'Cannot cancel approved Purchase Order &'.
MESSAGE E011: 'Insufficient authorization for PO & approval'.
MESSAGE E012: 'Business validation failed: &'.
MESSAGE E013: 'BAPI error in PO update: &'.
MESSAGE E014: 'Notification sending failed for &'.
MESSAGE E015: 'Workflow template ZWS90000001 not found'.

*&---------------------------------------------------------------------*
*& Warning Messages (W)
*&---------------------------------------------------------------------*
MESSAGE W001: 'Purchase Order & amount exceeds normal limits'.
MESSAGE W002: 'Approver & is currently out of office'.
MESSAGE W003: 'Approval deadline approaching for PO &'.
MESSAGE W004: 'Multiple approval requests pending for user &'.
MESSAGE W005: 'Purchase Order & requires special approval due to vendor'.
MESSAGE W006: 'Approval delegation active for user &'.
MESSAGE W007: 'Emergency approval used for PO &'.
MESSAGE W008: 'Approval comments are recommended for PO &'.
MESSAGE W009: 'PO & created outside normal business hours'.
MESSAGE W010: 'High value PO & requires additional documentation'.

*&---------------------------------------------------------------------*
*& Information Messages (I)
*&---------------------------------------------------------------------*
MESSAGE I001: 'Workflow started for Purchase Order &'.
MESSAGE I002: 'Approval request sent to &'.
MESSAGE I003: 'Purchase Order & approved by &'.
MESSAGE I004: 'Purchase Order & rejected by &'.
MESSAGE I005: 'Escalation triggered for PO & to user &'.
MESSAGE I006: 'Workflow completed for Purchase Order &'.
MESSAGE I007: 'Reminder notification sent for PO &'.
MESSAGE I008: 'Approval delegation configured for &'.
MESSAGE I009: 'Workflow cancelled for Purchase Order &'.
MESSAGE I010: 'Automatic approval applied to PO &'.

*&---------------------------------------------------------------------*
*& Success Messages (S)
*&---------------------------------------------------------------------*
MESSAGE S001: 'Purchase Order & successfully processed'.
MESSAGE S002: 'Approval workflow completed for PO &'.
MESSAGE S003: 'Notifications sent to all stakeholders'.
MESSAGE S004: 'Workflow configuration updated successfully'.
MESSAGE S005: 'Approval history archived for PO &'.
MESSAGE S006: 'Emergency approval granted for PO &'.
MESSAGE S007: 'Workflow deadline extended for PO &'.
MESSAGE S008: 'Approval delegation activated successfully'.
MESSAGE S009: 'PO & released and ready for processing'.
MESSAGE S010: 'Workflow monitoring report generated'.

*&---------------------------------------------------------------------*
*& Abort Messages (A)
*&---------------------------------------------------------------------*
MESSAGE A001: 'Critical workflow error - system administrator notified'.
MESSAGE A002: 'Database inconsistency detected in workflow &'.
MESSAGE A003: 'Workflow template corruption detected'.
MESSAGE A004: 'Security violation in approval process'.
MESSAGE A005: 'System resources exhausted - workflow terminated'.

*&---------------------------------------------------------------------*
*& Exit Messages (X)
*&---------------------------------------------------------------------*
MESSAGE X001: 'Workflow execution terminated by system'.
MESSAGE X002: 'Emergency workflow shutdown initiated'.
MESSAGE X003: 'Critical approval process failure'.
MESSAGE X004: 'Workflow data corruption detected'.
MESSAGE X005: 'System integrity violation in workflow'.
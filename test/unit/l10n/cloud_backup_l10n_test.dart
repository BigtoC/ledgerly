// Renders every Google Drive backup string in each shipped locale so a
// missing or untranslated entry fails here. Values come from the spec's
// Localization table (docs/superpowers/specs/2026-11-23-cloud-backup-design.md).

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ledgerly/l10n/app_localizations.dart';

Future<AppLocalizations> _resolve(Locale locale) async {
  const delegate = AppLocalizations.delegate;
  expect(delegate.isSupported(locale), isTrue);
  return delegate.load(locale);
}

void main() {
  test('English', () async {
    final l10n = await _resolve(const Locale('en'));
    expect(l10n.settingsBackupTile, 'Google Drive backup');
    expect(l10n.backupTitle, 'Google Drive backup');
    expect(
      l10n.backupIntro,
      'Back up all your Ledgerly data to your own Google Drive, then restore '
      'it on this or another device.',
    );
    expect(
      l10n.backupScopeNote,
      'Ledgerly can only open its own backup files. It cannot see your other '
      'Drive files.',
    );
    expect(
      l10n.backupPrivacyNote,
      'The backup is not encrypted. It is stored in your Google account, and '
      'anyone who can sign in to that account can restore it.',
    );
    expect(l10n.backupSectionAccount, 'Google account');
    expect(l10n.backupConnect, 'Connect Google account');
    expect(
      l10n.backupReconnectNeeded,
      'Ledgerly can no longer reach your Google Drive. Reconnect to keep '
      'backing up.',
    );
    expect(l10n.backupReconnect, 'Reconnect');
    expect(l10n.backupDisconnect, 'Disconnect');
    expect(l10n.backupDisconnectConfirmTitle, 'Disconnect Google account?');
    expect(l10n.backupSectionAutomatic, 'Automatic backup');
    expect(l10n.backupFrequencyOff, 'Off');
    expect(l10n.backupFrequencyDaily, 'Daily');
    expect(l10n.backupFrequencyWeekly, 'Weekly');
    expect(
      l10n.backupAutomaticNote,
      'Automatic backups run while Ledgerly is open.',
    );
    expect(l10n.backupNow, 'Back up now');
    expect(l10n.backupBackingUp, 'Backing up…');
    expect(
      l10n.backupLastBackup('Nov 23, 2026 2:05 PM', '1.2'),
      'Last backup: Nov 23, 2026 2:05 PM · 1.2 MB',
    );
    expect(l10n.backupNoBackupYet, 'This device has no backup yet.');
    expect(l10n.backupTileOverdue(3), 'Last backup 3 days ago');
    expect(l10n.backupSectionList, 'Backups in Google Drive');
    expect(
      l10n.backupListEmpty,
      'There are no backups in this Google account yet.',
    );
    expect(l10n.backupLoadFailed, "Couldn't reach Google Drive.");
    expect(l10n.backupRetry, 'Retry');
    expect(l10n.backupThisDevice, 'This device');
    expect(
      l10n.backupEntryDetails('Android', '0.10.4', '1.2'),
      'Android · Ledgerly 0.10.4 · 1.2 MB',
    );
    expect(
      l10n.backupEntryNeedsUpdate,
      'Update Ledgerly to restore this backup',
    );
    expect(l10n.backupRestore, 'Restore');
    expect(l10n.backupRestoreConfirmTitle, 'Restore this backup?');
    expect(
      l10n.backupRestoreConfirmBody('Nov 23, 2026 2:05 PM'),
      'All data on this device will be replaced by the backup from '
      'Nov 23, 2026 2:05 PM. This cannot be undone. Ledgerly restarts when '
      'it finishes.',
    );
    expect(l10n.backupRestoreOfferTitle, 'Restore from Google Drive?');
    expect(
      l10n.backupRestoreOfferBody('Nov 23, 2026 2:05 PM', 'iOS', '0.10.4'),
      'This Google account has a backup from Nov 23, 2026 2:05 PM '
      '(iOS · Ledgerly 0.10.4). Restore it? All data on this device will be '
      'replaced, and Ledgerly restarts when it finishes.',
    );
    expect(l10n.backupRestoring, 'Restoring…');
    expect(l10n.backupDeleteConfirmTitle, 'Delete this backup?');
    expect(
      l10n.backupDeleteConfirmBody('Nov 23, 2026 2:05 PM'),
      'The backup from Nov 23, 2026 2:05 PM will be deleted from your Google '
      'Drive. This cannot be undone.',
    );
    expect(
      l10n.backupFailedNoNetwork,
      "No internet connection. Try again when you're online.",
    );
    expect(
      l10n.backupFailedStorageFull,
      'Your Google storage is full. Free up space, then try again.',
    );
    expect(
      l10n.backupFailedNewerSchema,
      'This backup was made by a newer version of Ledgerly. Update Ledgerly, '
      'then try again.',
    );
    expect(
      l10n.backupFailedCorrupt,
      'The backup file is damaged. Nothing was changed.',
    );
  });

  test('zh-TW', () async {
    final l10n = await _resolve(const Locale('zh', 'TW'));
    expect(l10n.settingsBackupTile, 'Google 雲端硬碟備份');
    expect(l10n.backupTitle, 'Google 雲端硬碟備份');
    expect(
      l10n.backupIntro,
      '將所有 Ledgerly 資料備份到你自己的 Google 雲端硬碟，之後可在此裝置或其他裝置上還原。',
    );
    expect(l10n.backupScopeNote, 'Ledgerly 只能開啟自己的備份檔案，看不到你在雲端硬碟中的其他檔案。');
    expect(l10n.backupPrivacyNote, '備份未加密，會儲存在你的 Google 帳戶中，任何能登入該帳戶的人都能還原它。');
    expect(l10n.backupSectionAccount, 'Google 帳戶');
    expect(l10n.backupConnect, '連結 Google 帳戶');
    expect(
      l10n.backupReconnectNeeded,
      'Ledgerly 已無法存取你的 Google 雲端硬碟，請重新連結以繼續備份。',
    );
    expect(l10n.backupReconnect, '重新連結');
    expect(l10n.backupDisconnect, '中斷連結');
    expect(l10n.backupDisconnectConfirmTitle, '要中斷連結 Google 帳戶嗎？');
    expect(l10n.backupSectionAutomatic, '自動備份');
    expect(l10n.backupFrequencyOff, '關閉');
    expect(l10n.backupFrequencyDaily, '每日');
    expect(l10n.backupFrequencyWeekly, '每週');
    expect(l10n.backupAutomaticNote, '自動備份只會在 Ledgerly 開啟時執行。');
    expect(l10n.backupNow, '立即備份');
    expect(l10n.backupBackingUp, '正在備份…');
    expect(
      l10n.backupLastBackup('2026年11月23日 下午2:05', '1.2'),
      '上次備份：2026年11月23日 下午2:05 · 1.2 MB',
    );
    expect(l10n.backupNoBackupYet, '此裝置尚未備份。');
    expect(l10n.backupTileOverdue(3), '上次備份：3 天前');
    expect(l10n.backupSectionList, 'Google 雲端硬碟中的備份');
    expect(l10n.backupListEmpty, '此 Google 帳戶中還沒有備份。');
    expect(l10n.backupLoadFailed, '無法連線到 Google 雲端硬碟。');
    expect(l10n.backupRetry, '重試');
    expect(l10n.backupThisDevice, '此裝置');
    expect(
      l10n.backupEntryDetails('Android', '0.10.4', '1.2'),
      'Android · Ledgerly 0.10.4 · 1.2 MB',
    );
    expect(l10n.backupEntryNeedsUpdate, '更新 Ledgerly 後才能還原此備份');
    expect(l10n.backupRestore, '還原');
    expect(l10n.backupRestoreConfirmTitle, '要還原此備份嗎？');
    expect(
      l10n.backupRestoreConfirmBody('2026年11月23日 下午2:05'),
      '此裝置上的所有資料都會被 2026年11月23日 下午2:05 的備份取代，此操作無法復原。'
      '完成後 Ledgerly 會重新啟動。',
    );
    expect(l10n.backupRestoreOfferTitle, '要從 Google 雲端硬碟還原嗎？');
    expect(
      l10n.backupRestoreOfferBody('2026年11月23日 下午2:05', 'iOS', '0.10.4'),
      '此 Google 帳戶中有一份 2026年11月23日 下午2:05 的備份（iOS · Ledgerly 0.10.4），'
      '要還原嗎？此裝置上的所有資料都會被取代，完成後 Ledgerly 會重新啟動。',
    );
    expect(l10n.backupRestoring, '正在還原…');
    expect(l10n.backupDeleteConfirmTitle, '要刪除此備份嗎？');
    expect(
      l10n.backupDeleteConfirmBody('2026年11月23日 下午2:05'),
      '2026年11月23日 下午2:05 的備份將從你的 Google 雲端硬碟中刪除，此操作無法復原。',
    );
    expect(l10n.backupFailedNoNetwork, '沒有網路連線，請連線後再試一次。');
    expect(l10n.backupFailedStorageFull, '你的 Google 儲存空間已滿，請釋出空間後再試一次。');
    expect(
      l10n.backupFailedNewerSchema,
      '此備份由較新版本的 Ledgerly 建立，請更新 Ledgerly 後再試一次。',
    );
    expect(l10n.backupFailedCorrupt, '備份檔案已損毀，未做任何變更。');
  });

  test('zh-CN', () async {
    final l10n = await _resolve(const Locale('zh', 'CN'));
    expect(l10n.settingsBackupTile, 'Google 云端硬盘备份');
    expect(l10n.backupTitle, 'Google 云端硬盘备份');
    expect(
      l10n.backupIntro,
      '将所有 Ledgerly 数据备份到你自己的 Google 云端硬盘，之后可在此设备或其他设备上恢复。',
    );
    expect(l10n.backupScopeNote, 'Ledgerly 只能打开自己的备份文件，看不到你在云端硬盘中的其他文件。');
    expect(l10n.backupPrivacyNote, '备份未加密，会保存在你的 Google 账号中，任何能登录该账号的人都能恢复它。');
    expect(l10n.backupSectionAccount, 'Google 账号');
    expect(l10n.backupConnect, '关联 Google 账号');
    expect(
      l10n.backupReconnectNeeded,
      'Ledgerly 已无法访问你的 Google 云端硬盘，请重新关联以继续备份。',
    );
    expect(l10n.backupReconnect, '重新关联');
    expect(l10n.backupDisconnect, '断开关联');
    expect(l10n.backupDisconnectConfirmTitle, '要断开关联 Google 账号吗？');
    expect(l10n.backupSectionAutomatic, '自动备份');
    expect(l10n.backupFrequencyOff, '关闭');
    expect(l10n.backupFrequencyDaily, '每日');
    expect(l10n.backupFrequencyWeekly, '每周');
    expect(l10n.backupAutomaticNote, '自动备份只会在 Ledgerly 打开时运行。');
    expect(l10n.backupNow, '立即备份');
    expect(l10n.backupBackingUp, '正在备份…');
    expect(
      l10n.backupLastBackup('2026年11月23日 下午2:05', '1.2'),
      '上次备份：2026年11月23日 下午2:05 · 1.2 MB',
    );
    expect(l10n.backupNoBackupYet, '此设备尚未备份。');
    expect(l10n.backupTileOverdue(3), '上次备份：3 天前');
    expect(l10n.backupSectionList, 'Google 云端硬盘中的备份');
    expect(l10n.backupListEmpty, '此 Google 账号中还没有备份。');
    expect(l10n.backupLoadFailed, '无法连接到 Google 云端硬盘。');
    expect(l10n.backupRetry, '重试');
    expect(l10n.backupThisDevice, '此设备');
    expect(
      l10n.backupEntryDetails('Android', '0.10.4', '1.2'),
      'Android · Ledgerly 0.10.4 · 1.2 MB',
    );
    expect(l10n.backupEntryNeedsUpdate, '更新 Ledgerly 后才能恢复此备份');
    expect(l10n.backupRestore, '恢复');
    expect(l10n.backupRestoreConfirmTitle, '要恢复此备份吗？');
    expect(
      l10n.backupRestoreConfirmBody('2026年11月23日 下午2:05'),
      '此设备上的所有数据都将被 2026年11月23日 下午2:05 的备份替换，此操作无法撤销。'
      '完成后 Ledgerly 会重新启动。',
    );
    expect(l10n.backupRestoreOfferTitle, '要从 Google 云端硬盘恢复吗？');
    expect(
      l10n.backupRestoreOfferBody('2026年11月23日 下午2:05', 'iOS', '0.10.4'),
      '此 Google 账号中有一份 2026年11月23日 下午2:05 的备份（iOS · Ledgerly 0.10.4），'
      '要恢复吗？此设备上的所有数据都将被替换，完成后 Ledgerly 会重新启动。',
    );
    expect(l10n.backupRestoring, '正在恢复…');
    expect(l10n.backupDeleteConfirmTitle, '要删除此备份吗？');
    expect(
      l10n.backupDeleteConfirmBody('2026年11月23日 下午2:05'),
      '2026年11月23日 下午2:05 的备份将从你的 Google 云端硬盘中删除，此操作无法撤销。',
    );
    expect(l10n.backupFailedNoNetwork, '没有网络连接，请联网后重试。');
    expect(l10n.backupFailedStorageFull, '你的 Google 存储空间已满，请释放空间后重试。');
    expect(
      l10n.backupFailedNewerSchema,
      '此备份由较新版本的 Ledgerly 创建，请更新 Ledgerly 后重试。',
    );
    expect(l10n.backupFailedCorrupt, '备份文件已损坏，未做任何更改。');
  });

  // Google's help article "Manage links between your Google Account & apps
  // from other developers" (support.google.com/accounts/answer/13533235,
  // checked 2026-11-25) calls the page that removes an app's access the
  // Google Account's "linked apps page" (zh-Hant 「連結的應用程式」頁面,
  // zh-Hans “关联的应用”页面), no longer "third-party connections".
  test(
    'backupDisconnectConfirmBody names Google\'s linked apps page',
    () async {
      final en = await _resolve(const Locale('en'));
      final zhTw = await _resolve(const Locale('zh', 'TW'));
      final zhCn = await _resolve(const Locale('zh', 'CN'));
      expect(
        en.backupDisconnectConfirmBody,
        'Backups stop on this device only. Other devices and the backups in '
        "your Google Drive are not affected. To remove Ledgerly's access on "
        "every device, remove it on your Google Account's linked apps page.",
      );
      expect(
        zhTw.backupDisconnectConfirmBody,
        '只有此裝置會停止備份，其他裝置和 Google 雲端硬碟中的備份都不受影響。'
        '若要取消 Ledgerly 在所有裝置上的存取權，請在 Google 帳戶的「連結的應用程式」'
        '頁面中移除 Ledgerly。',
      );
      expect(
        zhCn.backupDisconnectConfirmBody,
        '只有此设备会停止备份，其他设备和 Google 云端硬盘中的备份都不受影响。'
        '若要取消 Ledgerly 在所有设备上的访问权限，请在 Google 账号的“关联的应用”'
        '页面中移除 Ledgerly。',
      );
    },
  );
}

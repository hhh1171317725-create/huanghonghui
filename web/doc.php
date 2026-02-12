<?php
/**
 * 文档下载页：列出 docs 目录下的 Word(.docx) 和 Excel(.xlsx) 文件，可点击下载
 */
header('Content-Type: text/html; charset=utf-8');
$docsDir = __DIR__ . '/docs';
$baseUrl = rtrim(dirname($_SERVER['SCRIPT_NAME']), '/');
$allowed = array('docx', 'doc', 'xlsx', 'xls', 'pdf');
$files = array();

if (is_dir($docsDir)) {
    foreach (scandir($docsDir) as $name) {
        if ($name === '.' || $name === '..') continue;
        $path = $docsDir . '/' . $name;
        if (!is_file($path)) continue;
        $ext = strtolower(pathinfo($name, PATHINFO_EXTENSION));
        if (in_array($ext, $allowed)) {
            $files[] = array(
                'name' => $name,
                'size' => filesize($path),
                'time' => filemtime($path),
                'ext'  => $ext
            );
        }
    }
    usort($files, function ($a, $b) { return $b['time'] - $a['time']; });
}
?>
<!DOCTYPE html>
<html lang="zh-CN">
<head>
  <meta charset="UTF-8">
  <meta name="viewport" content="width=device-width, initial-scale=1.0">
  <title>文档下载</title>
  <style>
    * { margin: 0; padding: 0; box-sizing: border-box; }
    body {
      min-height: 100vh;
      background: linear-gradient(160deg, #1e293b 0%, #0f172a 100%);
      font-family: "Segoe UI", "Microsoft YaHei", sans-serif;
      padding: 24px;
      color: #e2e8f0;
    }
    h1 { font-size: 1.5rem; margin-bottom: 20px; color: #f8fafc; }
    .back { margin-bottom: 16px; }
    .back a { color: #94a3b8; text-decoration: none; }
    .back a:hover { color: #fff; }
    .list { background: #0f172a; border: 1px solid #334155; border-radius: 12px; overflow: hidden; }
    .list table { width: 100%; border-collapse: collapse; }
    .list th, .list td { padding: 12px 16px; text-align: left; border-bottom: 1px solid #334155; }
    .list th { background: #1e293b; color: #94a3b8; font-weight: 600; }
    .list tr:last-child td { border-bottom: none; }
    .list tr:hover { background: #1e293b; }
    .list a { color: #60a5fa; text-decoration: none; }
    .list a:hover { text-decoration: underline; }
    .size { color: #94a3b8; font-size: 0.9em; }
    .empty { padding: 40px; text-align: center; color: #64748b; }
  </style>
</head>
<body>
  <div class="back"><a href="<?php echo htmlspecialchars($baseUrl ?: '/'); ?>">← 返回首页</a></div>
  <h1>文档下载</h1>
  <div class="list">
    <?php if (empty($files)): ?>
      <div class="empty">暂无文档。请将 Word(.docx) 或 Excel(.xlsx) 放到网站的 docs 目录下。</div>
    <?php else: ?>
      <table>
        <thead>
          <tr><th>文件名</th><th>大小</th><th>修改时间</th><th>操作</th></tr>
        </thead>
        <tbody>
          <?php foreach ($files as $f):
            $size = $f['size'] >= 1048576 ? round($f['size']/1048576, 2).' MB' : round($f['size']/1024, 2).' KB';
            $time = date('Y-m-d H:i', $f['time']);
            $url = $baseUrl . '/docs/' . rawurlencode($f['name']);
          ?>
          <tr>
            <td><?php echo htmlspecialchars($f['name']); ?></td>
            <td class="size"><?php echo $size; ?></td>
            <td class="size"><?php echo $time; ?></td>
            <td><a href="<?php echo htmlspecialchars($url); ?>" download>下载</a></td>
          </tr>
          <?php endforeach; ?>
        </tbody>
      </table>
    <?php endif; ?>
  </div>
</body>
</html>

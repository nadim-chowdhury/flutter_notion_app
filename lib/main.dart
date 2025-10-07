import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';

void main() {
  runApp(const NotionCloneApp());
}

class NotionCloneApp extends StatelessWidget {
  const NotionCloneApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Notion Clone',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: const NotionHomePage(),
    );
  }
}

// Data Models
enum BlockType {
  text,
  heading1,
  heading2,
  heading3,
  bulletList,
  numberedList,
  todo,
  code,
  divider,
  quote,
  callout,
  toggle,
}

class TextSpan {
  String text;
  bool bold;
  bool italic;
  bool underline;
  bool code;
  bool strikethrough;
  Color? color;

  TextSpan({
    required this.text,
    this.bold = false,
    this.italic = false,
    this.underline = false,
    this.code = false,
    this.strikethrough = false,
    this.color,
  });

  Map<String, dynamic> toJson() => {
    'text': text,
    'bold': bold,
    'italic': italic,
    'underline': underline,
    'code': code,
    'strikethrough': strikethrough,
  };
}

class ContentBlock {
  String id;
  BlockType type;
  String content;
  List<TextSpan> richContent;
  bool isChecked;
  bool isExpanded;
  String? backgroundColor;
  List<ContentBlock> children;

  ContentBlock({
    required this.id,
    required this.type,
    this.content = '',
    List<TextSpan>? richContent,
    this.isChecked = false,
    this.isExpanded = true,
    this.backgroundColor,
    List<ContentBlock>? children,
  })  : richContent = richContent ?? [],
        children = children ?? [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'type': type.name,
    'content': content,
    'isChecked': isChecked,
    'isExpanded': isExpanded,
  };
}

class NotionPage {
  String id;
  String title;
  String icon;
  List<ContentBlock> blocks;
  DateTime createdAt;
  DateTime updatedAt;
  String? parentId;
  bool isFavorite;
  List<String> tags;
  String coverImage;

  NotionPage({
    required this.id,
    required this.title,
    this.icon = '📄',
    List<ContentBlock>? blocks,
    DateTime? createdAt,
    DateTime? updatedAt,
    this.parentId,
    this.isFavorite = false,
    List<String>? tags,
    this.coverImage = '',
  })  : blocks = blocks ?? [],
        createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now(),
        tags = tags ?? [];

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'icon': icon,
    'blocks': blocks.map((b) => b.toJson()).toList(),
    'createdAt': createdAt.toIso8601String(),
    'updatedAt': updatedAt.toIso8601String(),
    'isFavorite': isFavorite,
    'tags': tags,
  };
}

// Main Home Page
class NotionHomePage extends StatefulWidget {
  const NotionHomePage({super.key});

  @override
  State<NotionHomePage> createState() => _NotionHomePageState();
}

class _NotionHomePageState extends State<NotionHomePage> {
  List<NotionPage> pages = [];
  NotionPage? currentPage;
  bool isSidebarExpanded = true;
  String searchQuery = '';
  bool isDarkMode = false;
  List<NotionPage> recentPages = [];
  String selectedFilter = 'All';

  @override
  void initState() {
    super.initState();
    _initializePages();
  }

  void _initializePages() {
    pages = [
      NotionPage(
        id: '1',
        title: 'Getting Started Guide',
        icon: '🚀',
        isFavorite: true,
        tags: ['guide', 'tutorial'],
        blocks: [
          ContentBlock(id: '1-1', type: BlockType.heading1, content: 'Welcome to Notion Clone Pro'),
          ContentBlock(id: '1-2', type: BlockType.text, content: 'This is an advanced Notion clone with rich features.'),
          ContentBlock(id: '1-3', type: BlockType.callout, content: '💡 Pro Tip: Use keyboard shortcuts for faster editing!', backgroundColor: 'blue'),
          ContentBlock(id: '1-4', type: BlockType.heading2, content: 'New Features'),
          ContentBlock(id: '1-5', type: BlockType.bulletList, content: 'Drag and drop blocks'),
          ContentBlock(id: '1-6', type: BlockType.bulletList, content: 'Inline text formatting (bold, italic, underline)'),
          ContentBlock(id: '1-7', type: BlockType.bulletList, content: 'Nested pages and subpages'),
          ContentBlock(id: '1-8', type: BlockType.bulletList, content: 'Templates for quick start'),
          ContentBlock(id: '1-9', type: BlockType.bulletList, content: 'Export to Markdown'),
          ContentBlock(id: '1-10', type: BlockType.bulletList, content: 'Favorites and tags'),
          ContentBlock(
            id: '1-11', 
            type: BlockType.toggle, 
            content: 'Click to expand keyboard shortcuts',
            children: [
              ContentBlock(id: '1-11-1', type: BlockType.text, content: 'Ctrl+B - Bold'),
              ContentBlock(id: '1-11-2', type: BlockType.text, content: 'Ctrl+I - Italic'),
              ContentBlock(id: '1-11-3', type: BlockType.text, content: 'Ctrl+U - Underline'),
            ],
          ),
        ],
      ),
      NotionPage(
        id: '2',
        title: 'My Tasks & Projects',
        icon: '✅',
        isFavorite: true,
        tags: ['tasks', 'productivity'],
        blocks: [
          ContentBlock(id: '2-1', type: BlockType.heading1, content: 'Daily Tasks'),
          ContentBlock(id: '2-2', type: BlockType.todo, content: 'Review pull requests', isChecked: true),
          ContentBlock(id: '2-3', type: BlockType.todo, content: 'Write documentation'),
          ContentBlock(id: '2-4', type: BlockType.todo, content: 'Team meeting at 3 PM'),
          ContentBlock(id: '2-5', type: BlockType.divider),
          ContentBlock(id: '2-6', type: BlockType.heading2, content: 'Week Goals'),
          ContentBlock(id: '2-7', type: BlockType.todo, content: 'Complete feature implementation'),
          ContentBlock(id: '2-8', type: BlockType.todo, content: 'Code review sessions'),
        ],
      ),
      NotionPage(
        id: '3',
        title: 'Code Snippets Library',
        icon: '💻',
        tags: ['code', 'reference'],
        blocks: [
          ContentBlock(id: '3-1', type: BlockType.heading2, content: 'Flutter Snippets'),
          ContentBlock(id: '3-2', type: BlockType.code, content: 'void main() {\n  runApp(MyApp());\n}'),
          ContentBlock(id: '3-3', type: BlockType.heading2, content: 'Useful Functions'),
          ContentBlock(id: '3-4', type: BlockType.code, content: 'String formatDate(DateTime date) {\n  return DateFormat.yMd().format(date);\n}'),
        ],
      ),
      NotionPage(
        id: '4',
        title: 'Meeting Notes',
        icon: '📝',
        parentId: '2',
        blocks: [
          ContentBlock(id: '4-1', type: BlockType.heading1, content: 'Team Sync - Oct 2025'),
          ContentBlock(id: '4-2', type: BlockType.quote, content: 'Focus on user experience improvements'),
          ContentBlock(id: '4-3', type: BlockType.bulletList, content: 'New feature discussion'),
          ContentBlock(id: '4-4', type: BlockType.bulletList, content: 'Performance optimization'),
        ],
      ),
    ];
    currentPage = pages.first;
    recentPages = pages.take(3).toList();
  }

  void _addNewPage({String? templateType}) {
    List<ContentBlock> templateBlocks = [];
    String templateIcon = '📄';
    String templateTitle = 'Untitled';

    if (templateType == 'meeting') {
      templateIcon = '📝';
      templateTitle = 'Meeting Notes';
      templateBlocks = [
        ContentBlock(id: 'temp-1', type: BlockType.heading1, content: 'Meeting Title'),
        ContentBlock(id: 'temp-2', type: BlockType.text, content: 'Date: ${DateTime.now().toString().split(' ')[0]}'),
        ContentBlock(id: 'temp-3', type: BlockType.heading2, content: 'Attendees'),
        ContentBlock(id: 'temp-4', type: BlockType.bulletList, content: ''),
        ContentBlock(id: 'temp-5', type: BlockType.heading2, content: 'Agenda'),
        ContentBlock(id: 'temp-6', type: BlockType.bulletList, content: ''),
        ContentBlock(id: 'temp-7', type: BlockType.heading2, content: 'Action Items'),
        ContentBlock(id: 'temp-8', type: BlockType.todo, content: ''),
      ];
    } else if (templateType == 'task') {
      templateIcon = '✅';
      templateTitle = 'Task List';
      templateBlocks = [
        ContentBlock(id: 'temp-1', type: BlockType.heading1, content: 'Task List'),
        ContentBlock(id: 'temp-2', type: BlockType.heading2, content: 'To Do'),
        ContentBlock(id: 'temp-3', type: BlockType.todo, content: ''),
        ContentBlock(id: 'temp-4', type: BlockType.heading2, content: 'In Progress'),
        ContentBlock(id: 'temp-5', type: BlockType.todo, content: ''),
        ContentBlock(id: 'temp-6', type: BlockType.heading2, content: 'Completed'),
        ContentBlock(id: 'temp-7', type: BlockType.todo, content: '', isChecked: true),
      ];
    } else if (templateType == 'doc') {
      templateIcon = '📋';
      templateTitle = 'Documentation';
      templateBlocks = [
        ContentBlock(id: 'temp-1', type: BlockType.heading1, content: 'Document Title'),
        ContentBlock(id: 'temp-2', type: BlockType.callout, content: '📌 Summary or key points', backgroundColor: 'yellow'),
        ContentBlock(id: 'temp-3', type: BlockType.heading2, content: 'Overview'),
        ContentBlock(id: 'temp-4', type: BlockType.text, content: ''),
        ContentBlock(id: 'temp-5', type: BlockType.heading2, content: 'Details'),
        ContentBlock(id: 'temp-6', type: BlockType.bulletList, content: ''),
      ];
    }

    final newPage = NotionPage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: templateTitle,
      icon: templateIcon,
      blocks: templateBlocks,
    );
    
    setState(() {
      pages.add(newPage);
      currentPage = newPage;
      _addToRecent(newPage);
    });
  }

  void _addToRecent(NotionPage page) {
    recentPages.removeWhere((p) => p.id == page.id);
    recentPages.insert(0, page);
    if (recentPages.length > 5) recentPages.removeLast();
  }

  void _deletePage(String pageId) {
    setState(() {
      pages.removeWhere((p) => p.id == pageId);
      recentPages.removeWhere((p) => p.id == pageId);
      if (currentPage?.id == pageId) {
        currentPage = pages.isNotEmpty ? pages.first : null;
      }
    });
  }

  void _duplicatePage(NotionPage page) {
    final duplicated = NotionPage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: '${page.title} (Copy)',
      icon: page.icon,
      blocks: page.blocks.map((b) => ContentBlock(
        id: '${DateTime.now().millisecondsSinceEpoch}-${b.id}',
        type: b.type,
        content: b.content,
        isChecked: b.isChecked,
      )).toList(),
    );
    setState(() {
      pages.add(duplicated);
      currentPage = duplicated;
    });
  }

  void _toggleFavorite(NotionPage page) {
    setState(() {
      page.isFavorite = !page.isFavorite;
    });
  }

  void _exportToMarkdown(NotionPage page) {
    final buffer = StringBuffer();
    buffer.writeln('# ${page.title}\n');
    
    for (var block in page.blocks) {
      switch (block.type) {
        case BlockType.heading1:
          buffer.writeln('# ${block.content}\n');
          break;
        case BlockType.heading2:
          buffer.writeln('## ${block.content}\n');
          break;
        case BlockType.heading3:
          buffer.writeln('### ${block.content}\n');
          break;
        case BlockType.bulletList:
          buffer.writeln('- ${block.content}');
          break;
        case BlockType.numberedList:
          buffer.writeln('1. ${block.content}');
          break;
        case BlockType.todo:
          buffer.writeln('- [${block.isChecked ? 'x' : ' '}] ${block.content}');
          break;
        case BlockType.code:
          buffer.writeln('```\n${block.content}\n```\n');
          break;
        case BlockType.quote:
          buffer.writeln('> ${block.content}\n');
          break;
        case BlockType.divider:
          buffer.writeln('---\n');
          break;
        default:
          buffer.writeln('${block.content}\n');
      }
    }

    Clipboard.setData(ClipboardData(text: buffer.toString()));
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Exported to clipboard as Markdown!'))
    );
  }

  List<NotionPage> get filteredPages {
    var filtered = pages.where((p) {
      final matchesSearch = searchQuery.isEmpty || 
          p.title.toLowerCase().contains(searchQuery.toLowerCase());
      final matchesFilter = selectedFilter == 'All' ||
          (selectedFilter == 'Favorites' && p.isFavorite) ||
          (selectedFilter == 'Recent' && recentPages.contains(p));
      return matchesSearch && matchesFilter;
    }).toList();

    // Show parent pages (not nested)
    return filtered.where((p) => p.parentId == null).toList();
  }

  List<NotionPage> getChildPages(String parentId) {
    return pages.where((p) => p.parentId == parentId).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Row(
        children: [
          // Sidebar
          AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            width: isSidebarExpanded ? 280 : 0,
            child: isSidebarExpanded ? _buildSidebar() : const SizedBox(),
          ),
          // Main Content Area
          Expanded(
            child: Column(
              children: [
                _buildTopBar(),
                Expanded(
                  child: currentPage != null
                      ? PageEditor(
                          page: currentPage!,
                          onPageUpdated: () => setState(() {
                            currentPage!.updatedAt = DateTime.now();
                            _addToRecent(currentPage!);
                          }),
                        )
                      : _buildEmptyState(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSidebar() {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withOpacity(0.3),
        border: Border(
          right: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Column(
        children: [
          // Sidebar Header
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Row(
              children: [
                const CircleAvatar(
                  radius: 16,
                  child: Icon(Icons.person, size: 18),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'My Workspace',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.settings, size: 20),
                  onPressed: () => _showSettingsDialog(),
                ),
              ],
            ),
          ),
          // Search
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'Search pages...',
                prefixIcon: const Icon(Icons.search, size: 20),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(8),
                  borderSide: BorderSide.none,
                ),
                filled: true,
                contentPadding: const EdgeInsets.symmetric(vertical: 8),
              ),
              onChanged: (value) => setState(() => searchQuery = value),
            ),
          ),
          const SizedBox(height: 12),
          // Filter Chips
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12.0),
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ['All', 'Favorites', 'Recent'].map((filter) {
                  return Padding(
                    padding: const EdgeInsets.only(right: 8.0),
                    child: FilterChip(
                      label: Text(filter),
                      selected: selectedFilter == filter,
                      onSelected: (selected) {
                        setState(() => selectedFilter = filter);
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          // Pages List
          Expanded(
            child: ListView.builder(
              itemCount: filteredPages.length,
              itemBuilder: (context, index) {
                final page = filteredPages[index];
                return _buildPageItem(page, 0);
              },
            ),
          ),
          // Template Button
          Padding(
            padding: const EdgeInsets.all(12.0),
            child: PopupMenuButton<String>(
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border.all(color: Theme.of(context).colorScheme.primary),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: const [
                    Icon(Icons.add, size: 18),
                    SizedBox(width: 8),
                    Text('New Page'),
                  ],
                ),
              ),
              itemBuilder: (context) => [
                const PopupMenuItem(value: 'blank', child: Text('📄 Blank Page')),
                const PopupMenuItem(value: 'meeting', child: Text('📝 Meeting Notes')),
                const PopupMenuItem(value: 'task', child: Text('✅ Task List')),
                const PopupMenuItem(value: 'doc', child: Text('📋 Documentation')),
              ],
              onSelected: (value) {
                if (value == 'blank') {
                  _addNewPage();
                } else {
                  _addNewPage(templateType: value);
                }
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPageItem(NotionPage page, int depth) {
    final isSelected = currentPage?.id == page.id;
    final childPages = getChildPages(page.id);
    
    return Column(
      children: [
        Container(
          margin: EdgeInsets.only(left: depth * 16.0 + 8, right: 8, top: 2, bottom: 2),
          decoration: BoxDecoration(
            color: isSelected ? Theme.of(context).colorScheme.primaryContainer.withOpacity(0.5) : null,
            borderRadius: BorderRadius.circular(6),
          ),
          child: ListTile(
            dense: true,
            leading: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (childPages.isNotEmpty)
                  Icon(
                    Icons.arrow_right,
                    size: 16,
                    color: Colors.grey,
                  ),
                Text(page.icon, style: const TextStyle(fontSize: 18)),
              ],
            ),
            title: Text(
              page.title,
              style: TextStyle(
                fontSize: 14,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (page.isFavorite)
                  const Icon(Icons.star, size: 16, color: Colors.amber),
                PopupMenuButton(
                  icon: const Icon(Icons.more_horiz, size: 18),
                  itemBuilder: (context) => [
                    PopupMenuItem(
                      value: 'favorite',
                      child: Row(
                        children: [
                          Icon(page.isFavorite ? Icons.star : Icons.star_border, size: 18),
                          const SizedBox(width: 8),
                          Text(page.isFavorite ? 'Remove from Favorites' : 'Add to Favorites'),
                        ],
                      ),
                    ),
                    const PopupMenuItem(value: 'duplicate', child: Text('Duplicate')),
                    const PopupMenuItem(value: 'export', child: Text('Export as Markdown')),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Text('Delete', style: TextStyle(color: Colors.red)),
                    ),
                  ],
                  onSelected: (value) {
                    switch (value) {
                      case 'favorite':
                        _toggleFavorite(page);
                        break;
                      case 'duplicate':
                        _duplicatePage(page);
                        break;
                      case 'export':
                        _exportToMarkdown(page);
                        break;
                      case 'delete':
                        _deletePage(page.id);
                        break;
                    }
                  },
                ),
              ],
            ),
            onTap: () {
              setState(() {
                currentPage = page;
                _addToRecent(page);
              });
            },
          ),
        ),
        ...childPages.map((child) => _buildPageItem(child, depth + 1)),
      ],
    );
  }

  Widget _buildTopBar() {
    return Container(
      height: 50,
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: Theme.of(context).dividerColor),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            icon: Icon(isSidebarExpanded ? Icons.menu_open : Icons.menu),
            onPressed: () => setState(() => isSidebarExpanded = !isSidebarExpanded),
          ),
          if (currentPage != null) ...[
            const SizedBox(width: 8),
            Text(currentPage!.icon, style: const TextStyle(fontSize: 20)),
            const SizedBox(width: 8),
            Text(
              currentPage!.title,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
            ),
          ],
          const Spacer(),
          if (currentPage != null)
            IconButton(
              icon: Icon(
                currentPage!.isFavorite ? Icons.star : Icons.star_border,
                color: currentPage!.isFavorite ? Colors.amber : null,
              ),
              onPressed: () => _toggleFavorite(currentPage!),
            ),
          IconButton(
            icon: const Icon(Icons.ios_share),
            onPressed: () => currentPage != null ? _exportToMarkdown(currentPage!) : null,
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: () {},
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.description_outlined, size: 64, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No page selected',
            style: TextStyle(fontSize: 18, color: Colors.grey[600]),
          ),
          const SizedBox(height: 8),
          Text(
            'Create a new page or select one from the sidebar',
            style: TextStyle(fontSize: 14, color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  void _showSettingsDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Settings'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SwitchListTile(
              title: const Text('Dark Mode'),
              value: isDarkMode,
              onChanged: (value) {
                setState(() => isDarkMode = value);
                Navigator.pop(context);
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Page Editor with Enhanced Features
class PageEditor extends StatefulWidget {
  final NotionPage page;
  final VoidCallback onPageUpdated;

  const PageEditor({
    super.key,
    required this.page,
    required this.onPageUpdated,
  });

  @override
  State<PageEditor> createState() => _PageEditorState();
}

class _PageEditorState extends State<PageEditor> {
  late TextEditingController titleController;
  int? focusedBlockIndex;
  int? draggedBlockIndex;
  Map<String, TextEditingController> blockControllers = {};

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.page.title);
    _initializeControllers();
  }

  void _initializeControllers() {
    for (var block in widget.page.blocks) {
      blockControllers[block.id] = TextEditingController(text: block.content);
    }
  }

  @override
  void didUpdateWidget(PageEditor oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.page.id != widget.page.id) {
      titleController.text = widget.page.title;
      _initializeControllers();
    }
  }

  @override
  void dispose() {
    titleController.dispose();
    for (var controller in blockControllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addBlock(BlockType type, [int? afterIndex]) {
    final newBlock = ContentBlock(
      id: '${widget.page.id}-${DateTime.now().millisecondsSinceEpoch}',
      type: type,
    );
    setState(() {
      if (afterIndex != null) {
        widget.page.blocks.insert(afterIndex + 1, newBlock);
        focusedBlockIndex = afterIndex + 1;
      } else {
        widget.page.blocks.add(newBlock);
        focusedBlockIndex = widget.page.blocks.length - 1;
      }
      blockControllers[newBlock.id] = TextEditingController(text: newBlock.content);
    });
    widget.onPageUpdated();
  }

  void _deleteBlock(int index) {
    setState(() {
      final block = widget.page.blocks[index];
      blockControllers[block.id]?.dispose();
      blockControllers.remove(block.id);
      widget.page.blocks.removeAt(index);
      if (focusedBlockIndex == index) focusedBlockIndex = null;
    });
    widget.onPageUpdated();
  }

  void _changeBlockType(int index, BlockType newType) {
    setState(() {
      widget.page.blocks[index].type = newType;
    });
    widget.onPageUpdated();
  }

  void _moveBlock(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) newIndex--;
      final block = widget.page.blocks.removeAt(oldIndex);
      widget.page.blocks.insert(newIndex, block);
    });
    widget.onPageUpdated();
  }

  void _duplicateBlock(int index) {
    final original = widget.page.blocks[index];
    final duplicate = ContentBlock(
      id: '${widget.page.id}-${DateTime.now().millisecondsSinceEpoch}',
      type: original.type,
      content: original.content,
      isChecked: original.isChecked,
    );
    setState(() {
      widget.page.blocks.insert(index + 1, duplicate);
      blockControllers[duplicate.id] = TextEditingController(text: duplicate.content);
    });
    widget.onPageUpdated();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 900),
        padding: const EdgeInsets.symmetric(horizontal: 96, vertical: 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Cover Image Placeholder
            if (widget.page.coverImage.isNotEmpty)
              Container(
                height: 200,
                margin: const EdgeInsets.only(bottom: 24),
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Center(child: Icon(Icons.image, size: 48)),
              ),
            // Page Icon
            GestureDetector(
              onTap: () => _showIconPicker(),
              child: MouseRegion(
                cursor: SystemMouseCursors.click,
                child: Container(
                  padding: const EdgeInsets.all(8),
                  child: Text(widget.page.icon, style: const TextStyle(fontSize: 48)),
                ),
              ),
            ),
            const SizedBox(height: 8),
            // Page Title
            TextField(
              controller: titleController,
              style: const TextStyle(fontSize: 40, fontWeight: FontWeight.bold),
              decoration: const InputDecoration(
                hintText: 'Untitled',
                border: InputBorder.none,
              ),
              onChanged: (value) {
                widget.page.title = value.isEmpty ? 'Untitled' : value;
                widget.onPageUpdated();
              },
            ),
            // Page Metadata
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 8.0),
              child: Wrap(
                spacing: 12,
                children: [
                  Text(
                    'Created: ${_formatDate(widget.page.createdAt)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                  Text(
                    'Updated: ${_formatDate(widget.page.updatedAt)}',
                    style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            // Content Blocks
            ReorderableListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: widget.page.blocks.length,
              onReorder: _moveBlock,
              buildDefaultDragHandles: false,
              itemBuilder: (context, index) {
                final block = widget.page.blocks[index];
                return ReorderableDragStartListener(
                  key: ValueKey(block.id),
                  index: index,
                  child: _buildBlock(block, index),
                );
              },
            ),
            // Add Block Button
            const SizedBox(height: 16),
            _buildAddBlockMenu(),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
  }

  Widget _buildBlock(ContentBlock block, int index) {
    return Padding(
      key: ValueKey(block.id),
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Block Handle with Drag
          SizedBox(
            width: 40,
            child: Row(
              children: [
                Icon(Icons.drag_indicator, size: 18, color: Colors.grey[400]),
                PopupMenuButton<String>(
                  icon: Icon(Icons.more_vert, size: 16, color: Colors.grey[400]),
                  tooltip: 'Block options',
                  itemBuilder: (context) => [
                    const PopupMenuItem(
                      value: 'text',
                      child: Row(children: [Icon(Icons.text_fields, size: 18), SizedBox(width: 8), Text('Text')]),
                    ),
                    const PopupMenuItem(
                      value: 'h1',
                      child: Row(children: [Icon(Icons.title, size: 18), SizedBox(width: 8), Text('Heading 1')]),
                    ),
                    const PopupMenuItem(
                      value: 'h2',
                      child: Row(children: [Icon(Icons.title, size: 18), SizedBox(width: 8), Text('Heading 2')]),
                    ),
                    const PopupMenuItem(
                      value: 'bullet',
                      child: Row(children: [Icon(Icons.list, size: 18), SizedBox(width: 8), Text('Bullet List')]),
                    ),
                    const PopupMenuItem(
                      value: 'todo',
                      child: Row(children: [Icon(Icons.check_box_outlined, size: 18), SizedBox(width: 8), Text('Todo')]),
                    ),
                    const PopupMenuItem(
                      value: 'code',
                      child: Row(children: [Icon(Icons.code, size: 18), SizedBox(width: 8), Text('Code')]),
                    ),
                    const PopupMenuItem(
                      value: 'quote',
                      child: Row(children: [Icon(Icons.format_quote, size: 18), SizedBox(width: 8), Text('Quote')]),
                    ),
                    const PopupMenuItem(
                      value: 'callout',
                      child: Row(children: [Icon(Icons.info_outline, size: 18), SizedBox(width: 8), Text('Callout')]),
                    ),
                    const PopupMenuItem(
                      value: 'toggle',
                      child: Row(children: [Icon(Icons.arrow_right, size: 18), SizedBox(width: 8), Text('Toggle')]),
                    ),
                    const PopupMenuDivider(),
                    const PopupMenuItem(
                      value: 'duplicate',
                      child: Row(children: [Icon(Icons.content_copy, size: 18), SizedBox(width: 8), Text('Duplicate')]),
                    ),
                    const PopupMenuItem(
                      value: 'delete',
                      child: Row(
                        children: [
                          Icon(Icons.delete_outline, size: 18, color: Colors.red),
                          SizedBox(width: 8),
                          Text('Delete', style: TextStyle(color: Colors.red))
                        ],
                      ),
                    ),
                  ],
                  onSelected: (value) {
                    if (value == 'delete') {
                      _deleteBlock(index);
                    } else if (value == 'duplicate') {
                      _duplicateBlock(index);
                    } else {
                      final typeMap = {
                        'text': BlockType.text,
                        'h1': BlockType.heading1,
                        'h2': BlockType.heading2,
                        'bullet': BlockType.bulletList,
                        'todo': BlockType.todo,
                        'code': BlockType.code,
                        'quote': BlockType.quote,
                        'callout': BlockType.callout,
                        'toggle': BlockType.toggle,
                      };
                      _changeBlockType(index, typeMap[value]!);
                    }
                  },
                ),
              ],
            ),
          ),
          // Block Content
          Expanded(child: _buildBlockContent(block, index)),
        ],
      ),
    );
  }

  Widget _buildBlockContent(ContentBlock block, int index) {
    Widget content;

    switch (block.type) {
      case BlockType.heading1:
        content = _buildEditableText(
          block,
          index,
          style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          hintText: 'Heading 1',
        );
        break;
      case BlockType.heading2:
        content = _buildEditableText(
          block,
          index,
          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          hintText: 'Heading 2',
        );
        break;
      case BlockType.heading3:
        content = _buildEditableText(
          block,
          index,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          hintText: 'Heading 3',
        );
        break;
      case BlockType.bulletList:
        content = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Padding(
              padding: EdgeInsets.only(top: 8, right: 8),
              child: Text('•', style: TextStyle(fontSize: 18)),
            ),
            Expanded(
              child: _buildEditableText(block, index, hintText: 'List item'),
            ),
          ],
        );
        break;
      case BlockType.numberedList:
        content = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 4, right: 8),
              child: Text('${index + 1}.', style: const TextStyle(fontSize: 16)),
            ),
            Expanded(
              child: _buildEditableText(block, index, hintText: 'List item'),
            ),
          ],
        );
        break;
      case BlockType.todo:
        content = Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2, right: 8),
              child: Checkbox(
                value: block.isChecked,
                onChanged: (value) {
                  setState(() {
                    block.isChecked = value ?? false;
                  });
                  widget.onPageUpdated();
                },
              ),
            ),
            Expanded(
              child: _buildEditableText(
                block,
                index,
                hintText: 'Todo',
                style: TextStyle(
                  decoration: block.isChecked ? TextDecoration.lineThrough : null,
                  color: block.isChecked ? Colors.grey : null,
                ),
              ),
            ),
          ],
        );
        break;
      case BlockType.code:
        content = Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: _buildEditableText(
            block,
            index,
            style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
            hintText: 'Code block',
            maxLines: null,
          ),
        );
        break;
      case BlockType.quote:
        content = Container(
          padding: const EdgeInsets.only(left: 16, top: 8, bottom: 8),
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: Theme.of(context).colorScheme.primary, width: 4),
            ),
          ),
          child: _buildEditableText(
            block,
            index,
            style: TextStyle(fontSize: 16, fontStyle: FontStyle.italic, color: Colors.grey[700]),
            hintText: 'Quote',
          ),
        );
        break;
      case BlockType.callout:
        content = Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: _getCalloutColor(block.backgroundColor),
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: Colors.grey[300]!),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text('💡', style: TextStyle(fontSize: 20)),
              const SizedBox(width: 12),
              Expanded(
                child: _buildEditableText(
                  block,
                  index,
                  hintText: 'Callout text',
                ),
              ),
            ],
          ),
        );
        break;
      case BlockType.toggle:
        content = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            InkWell(
              onTap: () {
                setState(() {
                  block.isExpanded = !block.isExpanded;
                });
              },
              child: Row(
                children: [
                  Icon(
                    block.isExpanded ? Icons.arrow_drop_down : Icons.arrow_right,
                    size: 24,
                  ),
                  Expanded(
                    child: _buildEditableText(
                      block,
                      index,
                      hintText: 'Toggle heading',
                      style: const TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            if (block.isExpanded && block.children.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(left: 24, top: 8),
                child: Column(
                  children: block.children.asMap().entries.map((entry) {
                    return _buildBlockContent(entry.value, entry.key);
                  }).toList(),
                ),
              ),
          ],
        );
        break;
      case BlockType.divider:
        content = const Divider(thickness: 2);
        break;
      default:
        content = _buildEditableText(block, index, hintText: 'Type / for commands');
    }

    return content;
  }

  Color _getCalloutColor(String? color) {
    switch (color) {
      case 'blue':
        return Colors.blue[50]!;
      case 'yellow':
        return Colors.yellow[50]!;
      case 'red':
        return Colors.red[50]!;
      case 'green':
        return Colors.green[50]!;
      default:
        return Colors.grey[100]!;
    }
  }

  Widget _buildEditableText(
    ContentBlock block,
    int index, {
    TextStyle? style,
    String? hintText,
    int? maxLines = 1,
  }) {
    final controller = blockControllers[block.id] ?? TextEditingController(text: block.content);
    
    return Focus(
      onFocusChange: (hasFocus) {
        if (hasFocus) {
          setState(() => focusedBlockIndex = index);
        }
      },
      child: TextField(
        controller: controller,
        style: style ?? const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          hintText: hintText,
          border: InputBorder.none,
          isDense: true,
        ),
        maxLines: maxLines,
        onChanged: (value) {
          block.content = value;
          widget.onPageUpdated();
        },
        onSubmitted: (value) {
          if (block.type == BlockType.toggle) {
            // Add child block
            final childBlock = ContentBlock(
              id: '${block.id}-${DateTime.now().millisecondsSinceEpoch}',
              type: BlockType.text,
            );
            setState(() {
              block.children.add(childBlock);
            });
          } else {
            _addBlock(BlockType.text, index);
          }
        },
      ),
    );
  }

  Widget _buildAddBlockMenu() {
    return PopupMenuButton<BlockType>(
      child: MouseRegion(
        cursor: SystemMouseCursors.click,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(6),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.add, size: 18),
              SizedBox(width: 8),
              Text('Add a block'),
            ],
          ),
        ),
      ),
      itemBuilder: (context) => [
        const PopupMenuItem(
          value: BlockType.text,
          child: Row(children: [Icon(Icons.text_fields, size: 18), SizedBox(width: 8), Text('Text')]),
        ),
        const PopupMenuItem(
          value: BlockType.heading1,
          child: Row(children: [Icon(Icons.title, size: 20), SizedBox(width: 8), Text('Heading 1')]),
        ),
        const PopupMenuItem(
          value: BlockType.heading2,
          child: Row(children: [Icon(Icons.title, size: 18), SizedBox(width: 8), Text('Heading 2')]),
        ),
        const PopupMenuItem(
          value: BlockType.heading3,
          child: Row(children: [Icon(Icons.title, size: 16), SizedBox(width: 8), Text('Heading 3')]),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: BlockType.bulletList,
          child: Row(children: [Icon(Icons.list, size: 18), SizedBox(width: 8), Text('Bullet List')]),
        ),
        const PopupMenuItem(
          value: BlockType.numberedList,
          child: Row(children: [Icon(Icons.format_list_numbered, size: 18), SizedBox(width: 8), Text('Numbered List')]),
        ),
        const PopupMenuItem(
          value: BlockType.todo,
          child: Row(children: [Icon(Icons.check_box, size: 18), SizedBox(width: 8), Text('Todo')]),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: BlockType.code,
          child: Row(children: [Icon(Icons.code, size: 18), SizedBox(width: 8), Text('Code Block')]),
        ),
        const PopupMenuItem(
          value: BlockType.quote,
          child: Row(children: [Icon(Icons.format_quote, size: 18), SizedBox(width: 8), Text('Quote')]),
        ),
        const PopupMenuItem(
          value: BlockType.callout,
          child: Row(children: [Icon(Icons.info_outline, size: 18), SizedBox(width: 8), Text('Callout')]),
        ),
        const PopupMenuItem(
          value: BlockType.toggle,
          child: Row(children: [Icon(Icons.arrow_right, size: 18), SizedBox(width: 8), Text('Toggle List')]),
        ),
        const PopupMenuItem(
          value: BlockType.divider,
          child: Row(children: [Icon(Icons.horizontal_rule, size: 18), SizedBox(width: 8), Text('Divider')]),
        ),
      ],
      onSelected: (type) => _addBlock(type),
    );
  }

  void _showIconPicker() {
    final icons = [
      '📄', '📝', '📋', '📌', '📍', '🚀', '✅', '💡', '🎯', '📊',
      '💻', '🎨', '📚', '🔥', '⭐', '🌟', '💎', '🎭', '🎪', '🎨',
      '📱', '⚡', '🌈', '🎵', '🎸', '🎹', '🎺', '🎻', '🎬', '📷',
    ];
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Choose Icon'),
        content: SizedBox(
          width: 300,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: icons.map((icon) {
              return InkWell(
                onTap: () {
                  setState(() {
                    widget.page.icon = icon;
                  });
                  widget.onPageUpdated();
                  Navigator.pop(context);
                },
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.grey[100],
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(icon, style: const TextStyle(fontSize: 28)),
                ),
              );
            }).toList(),
          ),
        ),
      ),
    );
  }
}
import 'package:flutter/material.dart';
import '../../core/constants/app_assets.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../data/services/site_content_service.dart';
import 'product_image_view.dart';
import 'social_links_bar.dart';
import 'studio_image_viewer.dart';

class _StoryChapter {
  final String title;
  final IconData icon;
  final List<String> paragraphs;
  final String? highlightQuote;

  const _StoryChapter({
    required this.title,
    required this.icon,
    required this.paragraphs,
    this.highlightQuote,
  });
}

/// Interactive palm story section displayed inline on the Home screen.
class PalmStorySection extends StatefulWidget {
  final bool isDesktop;

  const PalmStorySection({
    super.key,
    required this.isDesktop,
  });

  @override
  State<PalmStorySection> createState() => _PalmStorySectionState();
}

class _PalmStorySectionState extends State<PalmStorySection> {
  bool _isExpanded = false;

  static const List<_StoryChapter> _storyChapters = [
    _StoryChapter(
      title: 'من نخلةٍ على قارعة الطريق... وُلد رمز التميز',
      icon: Icons.park_rounded,
      paragraphs: [
        'في مدينة تريم، حيث تتجذر الأصالة في الأرض كما تتجذر النخيل، بدأت حكاية شعار لم يكن مجرد رسمٍ تجاري، بل ثمرة عينٍ أبصرت التميز فيما اعتاد الآخرون المرور بجانبه.',
        'على جانب أحد الطرق العامة بمدينة تريم في حضرموت، استوقفت نخلةٌ غير مألوفة رجلًا كان يحمل رؤيةً لمشروع صناعي طموح.',
        'كان ذلك الرجل هو مؤسس الصديق الصيفي، العم عبيد، رحمه الله.',
        'لم تكن تلك النخلة كغيرها من النخيل؛ فقد تميزت بجذوعها المتفرعة من أصل واحد، في تكوين طبيعي لافت للنظر، مختلف عما اعتاد الناس رؤيته.',
        'تأملها المؤسس، وأعجبه تفردها، فاختارها على الفور لتكون شعارًا يحمل هوية مشروعه.',
        'وهكذا، بعد تأسيس الصديق الصيفي عام 1999م، وفي حدود عام 2002م بحسب الرواية المتاحة، بدأت النخلة رحلتها من معلم طبيعي على طريق في تريم إلى رمز تجاري وصناعي يرافق مسيرة الصديق الصيفي.',
      ],
    ),
    _StoryChapter(
      title: 'التميز ليس في الاختلاف وحده',
      icon: Icons.auto_awesome_rounded,
      paragraphs: [
        'لم يكن ما يميز تلك النخلة أنها مختلفة في شكلها فحسب، بل إن اختلافها منحها حضورًا خاصًا بين ما يحيط بها من نخيل. ومن هنا تتجلى أولى دلالات اختيارها.',
        'ففي عالم تتعدد فيه المنتجات، وتتقارب فيه الصناعات، وتتشابه فيه الأسماء، لا يكفي أن يكون المرء واحدًا بين كثيرين؛ بل ينبغي أن يصنع لنفسه قيمةً تميزه.',
        'وكما تميزت تلك النخلة بين مثيلاتها دون أن تفقد أصالتها، يسعى الصديق الصيفي إلى أن يتميز بين نظرائه بجودة الصناعة، وإتقان التفاصيل، والحرص على تطوير منتجاته.',
        'فالتميز الذي نؤمن به ليس مجرد اختلاف في المظهر، بل قيمة تُبنى بالعمل، وتثبت بالجودة، وتترسخ بثقة الناس.',
      ],
      highlightQuote: '«الصديق الصيفي... رمز التميز في زمن التعدد»',
    ),
    _StoryChapter(
      title: 'نخلةٌ من حضرموت... وهويةٌ تضرب جذورها في الأرض',
      icon: Icons.public_rounded,
      paragraphs: [
        'لم يكن اختيار النخلة بعيدًا عن البيئة التي انطلق منها الصديق الصيفي. فالنخلة جزء أصيل من المشهد الحضرمي، وامتداد لحضارة عربية ارتبطت بالأرض والزراعة والعطاء والصبر.',
        'وفي حضرموت، لا تمثل النخلة مجرد شجرة مثمرة، بل تختزن في حضورها معاني الانتماء والارتباط بالأرض، والقدرة على العطاء عبر الأجيال.',
        'ولهذا حمل الشعار هوية المكان الذي نشأ فيه المشروع، وأصبح شاهدًا على جذوره الحضرمية والعربية. فمهما اتسعت آفاق العمل وتعددت المنتجات، يبقى للأصل مكانه، وللجذور قيمتها.',
      ],
      highlightQuote: '«نخلةٌ من أرض تريم، تحمل اسم صناعةٍ نشأت في حضرموت»',
    ),
    _StoryChapter(
      title: 'حين يلتقي عطاء النخلة برسالة المكيف',
      icon: Icons.wb_sunny_rounded,
      paragraphs: [
        'ومن أجمل ما تكشفه هذه الحكاية تلك العلاقة العميقة بين النخلة والمنتج الذي اشتهر به الصديق الصيفي.',
        'فالنخلة ترتبط في وجدان الناس بالصيف، حين تنضج ثمارها وتمنح الإنسان جانبًا من عطائها. أما المكيف الصحراوي، فتبرز قيمته في الصيف أيضًا، حين يشتد الحر ويبحث الإنسان عن الهواء البارد والراحة.',
        'اختلافٌ في الوسيلة، واتحادٌ في المعنى؛ فكلاهما يرتبط بحاجة الإنسان في فصل الصيف. وهكذا لم تعد النخلة مجرد رسم على المنتج، بل أصبحت رمزًا يحمل صلة طبيعية بين الاسم والموسم والمنفعة.',
      ],
      highlightQuote:
          '«النخلة تمنح ثمارها في موسم الحر، والمكيف يمنح برودته في موسم الحر»',
    ),
    _StoryChapter(
      title: 'من روح البيئة الصحراوية إلى ميدان الصناعة',
      icon: Icons.air_rounded,
      paragraphs: [
        'هناك أيضًا علاقة أخرى لا تقل جمالًا؛ فالنخيل من أبرز الأشجار المرتبطة بواحات المناطق الحارة والجافة، حيث يمثل حضور الماء والحياة والعطاء وسط بيئة قد تكون قاسية.',
        'أما المكيف الصحراوي، فيستند إلى مبدأ التبريد التبخيري باستخدام الماء والهواء، وهي تقنية ترتبط بظروف المناخ الحار، وتزداد فاعليتها عادةً عندما يكون الهواء جافًا.',
        'وكأن النخلة والمكيف يلتقيان في بيئة واحدة، وإن اختلف دور كل منهما: فالنخلة تعبّر عن قدرة الحياة على العطاء في المناخ الحار، والمكيف يمثل توظيف المعرفة والصناعة لتوفير الراحة للإنسان في ذلك المناخ. وفي هذا الالتقاء تتجسد علاقة جميلة بين الطبيعة والصناعة، وبين الأرض والابتكار.',
      ],
    ),
    _StoryChapter(
      title: 'جذعٌ واحد... وفروعٌ متعددة',
      icon: Icons.account_tree_rounded,
      paragraphs: [
        'لعل أكثر ما يلفت النظر في النخلة التي اختارها المؤسس هو تعدد جذوعها المنبثقة من أصل واحد. ويمكن أن نقرأ في هذا التكوين الطبيعي معنى يتجاوز الشكل الظاهر: فالجذع الواحد يذكرنا بالأصل الذي تبدأ منه المسيرة، والجذوع المتعددة تفتح أمامنا صورة النمو والتوسع وتنوع مجالات العمل.',
        'لقد بدأ الصديق الصيفي مشروعًا صناعيًا محليًا، ثم مضى في تطوير منتجاته وتوسيع خبراته وتنويع مجالات إنتاجه، حتى امتدت صناعاته لتشمل المكيفات الصحراوية، ومبردات المياه، والصناعات الكهربائية بمختلف منتجاتها، من صناديق العدادات الكهربائية وطبلونات التوزيع والتحكم إلى حاملات الكابلات (Cable Trays)، وغيرها من المنتجات والمجالات الصناعية.',
        'وهكذا، لم يعد الصديق الصيفي محصورًا في صناعة واحدة، بل أصبح اسمًا يحمل طموحًا صناعيًا متجددًا، تتعدد مجالاته وتتسع آفاقه، بينما تبقى الجودة والإتقان والتميز قيمًا راسخة تجمع بين جميع صناعاته.',
        'وكما تتفرع جذوع النخلة من أصل واحد، تتنوع صناعات الصديق الصيفي من هوية واحدة، تجمعها رؤية مشتركة وقيم ثابتة. وهنا تتجلى دلالة شعارنا بصورة أعمق؛ فالتعدد ليس مجرد وصف للمنافسة المحيطة بنا، بل أصبح أيضًا تعبيرًا عن تنوع صناعاتنا، واتساع مجالاتنا، وقدرتنا على مواصلة النمو دون التفريط في أصالتنا.',
      ],
      highlightQuote: '«أصلٌ واحد، وفروعٌ متعددة، وهويةٌ راسخة مهما اتسعت الآفاق»',
    ),
    _StoryChapter(
      title: 'رؤية المؤسس... حين يتحول الإعجاب إلى إرث',
      icon: Icons.favorite_rounded,
      paragraphs: [
        'ربما كانت اللحظة التي استوقفته فيها النخلة قصيرة، وربما لم يكن يتصور حينها أن ذلك الاختيار سيحمل كل هذه المعاني مع مرور السنوات. لكن بعض القرارات البسيطة في ظاهرها تترك أثرًا طويلًا في حياة المؤسسات.',
        'لقد اختار العم عبيد، رحمه الله، نخلةً أعجبته لأنها لم تكن شبيهة بما حولها. ومع مرور الوقت، أصبح اختياره جزءًا من هوية الصديق الصيفي وذاكرته، ورمزًا يمكن أن تتوارث الأجيال قصته ومعانيه.',
        'ولعل أبلغ ما في هذه الحكاية أن المؤسس لم يحتج إلى البحث بعيدًا عن بيئته ليجد ما يمثل مشروعه؛ فقد وجد الإلهام في أرضه، وبين نخيل مدينته، وعلى جانب طريق مألوف. لقد كانت تلك النخلة متجذرة في تربة حضرموت، وأصبحت صورتها متجذرة في هوية الصديق الصيفي.',
        'فالأجيال التي تواصل اليوم مسيرة الصديق الصيفي لا تحمل شعارًا تجاريًا فحسب، بل تحمل أمانة المحافظة على ما يمثله من قيم، ومسؤولية البناء على ما بدأه المؤسس. رحم الله العم عبيد، الذي ترك لنا أكثر من مشروع صناعي؛ ترك اسمًا، ورؤيةً، ورمزًا يحمل حكاية البداية.',
      ],
    ),
    _StoryChapter(
      title: 'من جذور الأمس إلى آفاق الغد',
      icon: Icons.trending_up_rounded,
      paragraphs: [
        'إن قصة نخلة الصديق الصيفي ليست مجرد ذكرى من الماضي، بل رسالة تمتد إلى المستقبل؛ رسالة تقول إن الأصالة لا تتعارض مع التطور، وإن الثبات على القيم لا يمنع تنوع المجالات، وإن التميز الحقيقي لا يُقاس بكثرة ما ننتج فحسب، بل بما نضيفه من جودة وقيمة وثقة في كل ما نصنع.',
        'لقد اختار المؤسس نخلةً متميزة بين النخيل، واليوم نواصل المسيرة بطموح أن تكون صناعات الصديق الصيفي متميزة بين مثيلاتها. وإذا كانت النخلة قد جمعت جذوعًا متعددة في أصل واحد، فإننا نطمح إلى أن تجمع هويتنا صناعاتٍ متعددة تحت مظلة واحدة، عنوانها الجودة والإتقان، وغايتها التميز والاستمرار.',
        'من نخلةٍ على طريق في تريم، إلى هويةٍ ترافق منتجاتنا ومسيرتنا الصناعية... تبقى حكاية الصديق الصيفي شاهدًا على أن بعض الرموز لا تُبتكر من فراغ، بل تولد من أرضٍ نحبها، ورؤيةٍ نؤمن بها، وإرثٍ نفخر بحمله.',
      ],
      highlightQuote:
          'الصديق الصيفي — رمز التميز في زمن التعدد\nمنذ عام 1999م، نمضي بجذورٍ راسخة، وطموحٍ متجدد، وإيمانٍ بأن الجودة هي التي تصنع التميز وتحافظ عليه.',
    ),
  ];

  @override
  Widget build(BuildContext context) {
    final isDesktop = widget.isDesktop;

    return ListenableBuilder(
      listenable: SiteContentService.instance,
      builder: (context, _) {
        final content = SiteContentService.instance;
        final storyMedia = content.media('palmStoryImage');
        final photoMedia = content.media('palmOriginalPhoto');
        final storyUrl = storyMedia.url.isNotEmpty
            ? storyMedia.url
            : AppAssets.originalPalmStory;
        final photoUrl = photoMedia.url.isNotEmpty
            ? photoMedia.url
            : AppAssets.originalPalmPhoto;

        final Widget palmImageCard = InkWell(
          onTap: () => openStudioImageViewer(
            context,
            images: [storyUrl, photoUrl],
            initialIndex: 0,
          ),
          borderRadius: BorderRadius.circular(20),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: AppColors.borderLight),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withAlpha(18),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: Stack(
                children: [
                  Semantics(
                    label: storyMedia.alt,
                    child: ProductImageView(
                      imageUrl: AppAssets.previewAssetFor(storyUrl),
                      height: isDesktop ? 360 : 230,
                      width: double.infinity,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Positioned(
                    bottom: 14,
                    right: 14,
                    left: 14,
                    child: Align(
                      alignment: Alignment.centerRight,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withAlpha(240),
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withAlpha(25),
                              blurRadius: 10,
                            ),
                          ],
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.park_rounded,
                              color: AppColors.primaryGreen,
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Text(
                                    content.text(
                                      'storyPalmCardTitle',
                                      'النخلة الأصلية • تريم - حضرموت',
                                    ),
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                      color: AppColors.textBlack,
                                    ),
                                  ),
                                  Text(
                                    content.text(
                                      'storyPalmCardSubtitle',
                                      'منذ عام 1999م — أصلٌ واحد وفروعٌ متعددة',
                                    ),
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppColors.textMuted,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );

        final Widget storyCopy = Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              decoration: BoxDecoration(
                color: AppColors.secondaryBrownSurface,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: AppColors.secondaryBrown.withAlpha(50),
                ),
              ),
              child: Text(
                content.text('storyBadge', 'حكاية الهوية • تريم - حضرموت'),
                style: const TextStyle(
                  color: AppColors.secondaryBrown,
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              content.text(
                'storyHeading',
                'من نخلةٍ على قارعة الطريق... وُلد رمز التميز',
              ),
              style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppColors.textBlack,
                  ),
            ),
            const SizedBox(height: 14),
            Text(
              content.text(
                'storyIntro',
                'بدأت حكاية شعار الصديق الصيفي على جانب طريق في مدينة تريم بحضرموت، حين استوقفت نخلةٌ متفرعة الجذوع من أصل واحد مؤسسَ المشروع العم عبيد رحمه الله، فاختارها لتصبح رمزاً لصناعةٍ تجمع بين الأصالة والجودة وتنوع الإنتاج منذ عام 1999م.',
              ),
              style: const TextStyle(
                fontSize: 15,
                color: AppColors.textDark,
                height: 1.75,
              ),
            ),
            const SizedBox(height: 12),
            Text(
              content.text(
                'storyQuote',
                '«هذه ليست نخلةً تشبه شعارنا... هذه هي النخلة التي وُلد منها شعارنا» 🌴',
              ),
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: AppColors.primaryGreenDark,
              ),
            ),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                ElevatedButton.icon(
                  onPressed: () => setState(() => _isExpanded = !_isExpanded),
                  icon: Icon(
                    _isExpanded
                        ? Icons.keyboard_arrow_up_rounded
                        : Icons.menu_book_rounded,
                    size: 18,
                  ),
                  label: Text(
                    _isExpanded
                        ? content.text('storyHideBtn', 'إخفاء تفاصيل الحكاية')
                        : content.text(
                            'storyReadMoreBtn',
                            'اقرأ حكاية النخلة كاملة',
                          ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primaryGreen,
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 22,
                      vertical: 14,
                    ),
                  ),
                ),
                OutlinedButton.icon(
                  onPressed: () => launchExternalUrl(
                    content.text(
                      'whatsappCatalogUrl',
                      AppStrings.whatsappCatalogUrl,
                    ),
                  ),
                  icon: const Icon(Icons.chat_rounded, size: 18),
                  label: Text(
                    content.text(
                      'socialWhatsappBtn',
                      'كتالوج المنتجات (واتساب)',
                    ),
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: AppColors.primaryGreenDark,
                    side: const BorderSide(color: AppColors.primaryGreen),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 14,
                    ),
                  ),
                ),
              ],
            ),
          ],
        );

        return Container(
          color: AppColors.backgroundSoft,
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 64.0 : 20.0,
            vertical: isDesktop ? 70.0 : 48.0,
          ),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1240),
              child: Column(
                children: [
                  isDesktop
                      ? Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Expanded(flex: 5, child: palmImageCard),
                            const SizedBox(width: 48),
                            Expanded(flex: 6, child: storyCopy),
                          ],
                        )
                      : Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            palmImageCard,
                            const SizedBox(height: 28),
                            storyCopy,
                          ],
                        ),
                  if (_isExpanded) ...[
                    const SizedBox(height: 36),
                    InkWell(
                      onTap: () => openStudioImageViewer(
                        context,
                        images: [storyUrl, photoUrl],
                        initialIndex: 1,
                      ),
                      borderRadius: BorderRadius.circular(18),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                          border: Border.all(color: AppColors.borderLight),
                        ),
                        child: Column(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Semantics(
                                label: photoMedia.alt,
                                child: ProductImageView(
                                  imageUrl: photoUrl,
                                  height: isDesktop ? 360 : 240,
                                  fit: BoxFit.contain,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Text(
                              content.text(
                                'storyPhotoCaption',
                                'صورة النخلة الأصلية على قارعة الطريق في تريم',
                              ),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    ..._storyChapters.map(
                      (chapter) => Padding(
                        padding: const EdgeInsets.only(bottom: 16),
                        child: _buildChapterCard(chapter, isDesktop),
                      ),
                    ),
                  ],
                  const SizedBox(height: 28),
                  const SocialFollowCard(),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildChapterCard(_StoryChapter chapter, bool isDesktop) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isDesktop ? 26 : 18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppColors.primaryGreenSurface,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  chapter.icon,
                  color: AppColors.primaryGreen,
                  size: 22,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  chapter.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textBlack,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ...chapter.paragraphs.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                p,
                style: const TextStyle(
                  fontSize: 14.5,
                  color: AppColors.textDark,
                  height: 1.75,
                ),
              ),
            ),
          ),
          if (chapter.highlightQuote != null)
            Container(
              width: double.infinity,
              margin: const EdgeInsets.only(top: 4),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: AppColors.primaryGreenSurface,
                borderRadius: BorderRadius.circular(12),
                border: const Border(
                  right: BorderSide(color: AppColors.primaryGreen, width: 4),
                ),
              ),
              child: Text(
                chapter.highlightQuote!,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreenDark,
                  height: 1.6,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

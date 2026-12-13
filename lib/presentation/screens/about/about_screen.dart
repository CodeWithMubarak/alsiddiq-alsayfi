import 'package:flutter/material.dart';
import '../../../core/constants/app_assets.dart';
import '../../../core/constants/app_colors.dart';
import '../../../core/constants/app_strings.dart';
import '../../widgets/responsive_layout.dart';
import '../../widgets/section_header.dart';
import '../../widgets/social_links_bar.dart';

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

class AboutScreen extends StatelessWidget {
  final Function(String route) onNavigate;

  const AboutScreen({super.key, required this.onNavigate});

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

  void _openImageLightbox(BuildContext context, String assetPath, String caption) {
    showDialog<void>(
      context: context,
      barrierColor: Colors.black87,
      builder: (ctx) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(16),
        child: Stack(
          alignment: Alignment.center,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(18),
              child: Container(
                color: Colors.white,
                constraints: const BoxConstraints(maxWidth: 960, maxHeight: 780),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: InteractiveViewer(
                        minScale: 0.8,
                        maxScale: 4.0,
                        child: Image.asset(assetPath, fit: BoxFit.contain),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(14),
                      child: Text(
                        caption,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: AppColors.textBlack,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Positioned(
              top: 10,
              left: 10,
              child: CircleAvatar(
                backgroundColor: Colors.black.withAlpha(180),
                child: IconButton(
                  icon: const Icon(Icons.close_rounded, color: Colors.white),
                  onPressed: () => Navigator.of(ctx).pop(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDesktop = ResponsiveLayout.isDesktop(context);

    return SingleChildScrollView(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: isDesktop ? 64.0 : 18.0,
          vertical: 44.0,
        ),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1180),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                const SectionHeader(
                  tag: 'حكاية الهوية والجذور • منذ عام 1999م',
                  title: 'من نخلةٍ على قارعة الطريق... وُلد رمز التميز',
                  subtitle:
                      'حكاية النخلة التي اختارها المؤسس العم عبيد رحمه الله لتصبح هوية الصديق الصيفي',
                ),
                const SizedBox(height: 36),

                // Heritage Showcase Card with Original Palm Photos & Brand Identity
                Container(
                  padding: EdgeInsets.all(isDesktop ? 32 : 18),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: [Color(0xFFF4FAF6), Colors.white],
                    ),
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.primaryGreen.withAlpha(55),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withAlpha(12),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      if (isDesktop)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              flex: 6,
                              child: _buildPhotoCard(
                                context,
                                assetPath: AppAssets.originalPalmStory,
                                caption: 'النخلة الأصلية في تريم ← شعار الصديق الصيفي',
                                height: 360,
                              ),
                            ),
                            const SizedBox(width: 20),
                            Expanded(
                              flex: 4,
                              child: _buildPhotoCard(
                                context,
                                assetPath: AppAssets.originalPalmPhoto,
                                caption: 'النخلة الأصلية بجذوعها المتفرعة من أصل واحد',
                                height: 360,
                              ),
                            ),
                          ],
                        )
                      else
                        Column(
                          children: [
                            _buildPhotoCard(
                              context,
                              assetPath: AppAssets.originalPalmStory,
                              caption: 'النخلة الأصلية في تريم ← شعار الصديق الصيفي',
                              height: 240,
                            ),
                            const SizedBox(height: 16),
                            _buildPhotoCard(
                              context,
                              assetPath: AppAssets.originalPalmPhoto,
                              caption: 'النخلة الأصلية بجذوعها المتفرعة من أصل واحد',
                              height: 240,
                            ),
                          ],
                        ),
                      const SizedBox(height: 24),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 16,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.primaryGreen,
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: const Text(
                          '«هذه ليست نخلةً تشبه شعارنا... هذه هي النخلة التي وُلد منها شعارنا» 🌴',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 40),

                // Story Chapters
                ...List.generate(_storyChapters.length, (index) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 20),
                    child: _buildStoryChapterCard(_storyChapters[index], isDesktop),
                  );
                }),

                const SizedBox(height: 24),

                // Vision, Mission & Values Pillars
                Wrap(
                  spacing: 24,
                  runSpacing: 24,
                  alignment: WrapAlignment.center,
                  children: [
                    _buildPillarCard(
                      icon: Icons.visibility_rounded,
                      title: 'رؤيتنا الصناعية',
                      description:
                          'أن نكون في الصديق الصيفي نموذجاً رائداً للصناعة الوطنية المتنوعة، انطلاقاً من حضرموت نحو آفاق أوسع بجودة ثابتة وتطوير مستمر.',
                    ),
                    _buildPillarCard(
                      icon: Icons.flag_rounded,
                      title: 'رسالتنا',
                      description:
                          'تصنيع مكيفات صحراوية ومبردات مياه ومنتجات وصناعات كهربائية (صناديق عدادات، طبلونات، حوامل كيبلات) تجمع بين الكفاءة والمتانة وسهولة الصيانة.',
                    ),
                    _buildPillarCard(
                      icon: Icons.verified_user_rounded,
                      title: 'قيمنا',
                      description:
                          'الأصالة المتجذرة في الإتقان، جودة التصنيع، الصيانة السهلة مع توفر قطع الغيار، والوفاء بثقة عملائنا منذ عام 1999م.',
                    ),
                  ],
                ),

                const SizedBox(height: 36),

                // Social & Catalog Links Card
                const SocialFollowCard(),

                const SizedBox(height: 40),

                // Back to home CTA
                ElevatedButton.icon(
                  onPressed: () => onNavigate('/'),
                  icon: const Icon(Icons.arrow_forward_rounded),
                  label: const Text(AppStrings.backToHome),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 32,
                      vertical: 18,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildPhotoCard(
    BuildContext context, {
    required String assetPath,
    required String caption,
    required double height,
  }) {
    return InkWell(
      onTap: () => _openImageLightbox(context, assetPath, caption),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.borderLight),
        ),
        clipBehavior: Clip.antiAlias,
        child: Column(
          children: [
            SizedBox(
              height: height,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  Image.asset(assetPath, fit: BoxFit.contain),
                  Positioned(
                    bottom: 10,
                    left: 10,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.black.withAlpha(160),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            Icons.zoom_in_rounded,
                            color: Colors.white,
                            size: 15,
                          ),
                          SizedBox(width: 4),
                          Text(
                            'تكبير',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              color: const Color(0xFFF8FBF9),
              child: Text(
                caption,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStoryChapterCard(_StoryChapter chapter, bool isDesktop) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(isDesktop ? 28 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: AppColors.borderLight),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withAlpha(8),
            blurRadius: 14,
            offset: const Offset(0, 4),
          ),
        ],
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
                  size: 24,
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  chapter.title,
                  style: const TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textBlack,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ...chapter.paragraphs.map(
            (p) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(
                p,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textDark,
                  height: 1.75,
                ),
              ),
            ),
          ),
          if (chapter.highlightQuote != null) ...[
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
              decoration: BoxDecoration(
                color: AppColors.primaryGreenSurface,
                borderRadius: BorderRadius.circular(12),
                border: const Border(
                  right: BorderSide(
                    color: AppColors.primaryGreen,
                    width: 4,
                  ),
                ),
              ),
              child: Text(
                chapter.highlightQuote!,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                  color: AppColors.primaryGreenDark,
                  height: 1.6,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildPillarCard({
    required IconData icon,
    required String title,
    required String description,
  }) {
    return Container(
      width: 360,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.primaryGreenSurface,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: AppColors.primaryGreen, size: 28),
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textBlack,
            ),
          ),
          const SizedBox(height: 10),
          Text(
            description,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textMuted,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

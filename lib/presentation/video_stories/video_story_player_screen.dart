import 'dart:async';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_text_styles.dart';
import '../../core/utils/haptic_util.dart';
import '../../data/models/video_story_model.dart';
import '../../services/kid_voice_service.dart';
import '../../services/premium_tts_service.dart';
import '../../services/tts_service.dart';
import '../../services/video_stories_service.dart';

class VideoStoryPlayerScreen extends StatefulWidget {
  final VideoStoryModel story;

  const VideoStoryPlayerScreen({
    Key? key,
    required this.story,
  }) : super(key: key);

  @override
  State<VideoStoryPlayerScreen> createState() => _VideoStoryPlayerScreenState();
}

class _VideoStoryPlayerScreenState extends State<VideoStoryPlayerScreen>
    with WidgetsBindingObserver {
  YoutubePlayerController? _ytController;
  late VideoStoryModel _currentStory;
  StreamSubscription? _videoStateSub;
  int _currentVideoIndex = 0;
  bool _isPlaying = false;
  bool _hasError = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _currentStory = widget.story;
    _currentVideoIndex = 0;
    _startPlayingCurrent();
  }

  void _startPlayingCurrent() {
    final vIds = _currentStory.videoIds;
    if (vIds.isEmpty) return;

    final videoId = vIds[_currentVideoIndex % vIds.length];
    _initPlayer(videoId);
  }

  void _initPlayer(String videoId) {
    _videoStateSub?.cancel();
    _ytController?.close();

    final controller = YoutubePlayerController.fromVideoId(
      videoId: videoId,
      autoPlay: true,
      params: const YoutubePlayerParams(
        showControls: true,
        showFullscreenButton: false,
        mute: false,
        playsInline: true,
        strictRelatedVideos: false,
      ),
    );

    setState(() {
      _hasError = false;
      _isPlaying = true;
      _ytController = controller;
    });

    _videoStateSub = controller.stream.listen((value) {
      if (!mounted) return;

      final isPlaying = value.playerState == PlayerState.playing;
      if (_isPlaying != isPlaying) {
        setState(() {
          _isPlaying = isPlaying;
        });
      }

      if (value.hasError && value.playerState == PlayerState.unknown) {
        debugPrint("[VIDEO STORY] Error on $videoId, trying next fallback...");
        _tryFallback();
        return;
      }

      if (value.playerState == PlayerState.ended) {
        VideoStoriesService.to.markStoryWatched(_currentStory.id);
      }
    }, onError: (_) => _tryFallback());
  }

  void _tryFallback() {
    if (!mounted) return;
    final vIds = _currentStory.videoIds;
    if (_currentVideoIndex + 1 < vIds.length) {
      _currentVideoIndex++;
      _startPlayingCurrent();
    } else {
      setState(() {
        _hasError = true;
      });
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _ytController?.pauseVideo();
      try {
        KidVoiceService.to.stop();
        PremiumTtsService.to.stop();
        TtsService.to.stop();
      } catch (_) {}
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _videoStateSub?.cancel();
    _ytController?.pauseVideo();
    _ytController?.close();
    try {
      KidVoiceService.to.stop();
      PremiumTtsService.to.stop();
      TtsService.to.stop();
    } catch (_) {}
    super.dispose();
  }

  void _playRelatedStory(VideoStoryModel nextStory) {
    HapticUtil.light();
    _videoStateSub?.cancel();
    _ytController?.pauseVideo();
    _ytController?.close();

    setState(() {
      _currentStory = nextStory;
      _currentVideoIndex = 0;
      _ytController = null;
    });

    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        _startPlayingCurrent();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final relatedStories = VideoStoriesService.to.stories
        .where((s) => s.id != _currentStory.id)
        .take(8)
        .toList();

    return PopScope(
      canPop: true,
      onPopInvokedWithResult: (didPop, result) {
        _ytController?.pauseVideo();
        try {
          KidVoiceService.to.stop();
          PremiumTtsService.to.stop();
          TtsService.to.stop();
        } catch (_) {}
      },
      child: Scaffold(
        backgroundColor: AppColors.bgDark,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Top Bar
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () {
                        HapticUtil.light();
                        _ytController?.pauseVideo();
                        Get.back();
                      },
                      icon: const Icon(
                        Icons.arrow_back_ios_new_rounded,
                        color: AppColors.textPrimary,
                        size: 22.0,
                      ),
                    ),
                    Expanded(
                      child: Text(
                        _currentStory.title,
                        style: AppTextStyles.bodyMediumBold.copyWith(
                          color: AppColors.textPrimary,
                          fontSize: 16.0,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 4.0),
                      decoration: BoxDecoration(
                        color: AppColors.gold.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(12.0),
                        border: Border.all(color: AppColors.gold.withOpacity(0.4)),
                      ),
                      child: Row(
                        children: const [
                          Icon(Icons.star_rounded, color: AppColors.gold, size: 14.0),
                          SizedBox(width: 4.0),
                          Text(
                            "+30 XP",
                            style: TextStyle(
                              fontFamily: 'FredokaOne',
                              color: AppColors.warningOrange,
                              fontSize: 11.0,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // YouTube Video Player Container
              Container(
                margin: const EdgeInsets.symmetric(horizontal: 16.0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(22.0),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.redAccent.withOpacity(0.25),
                      blurRadius: 18.0,
                      offset: const Offset(0, 4),
                    ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(22.0),
                  child: AspectRatio(
                    aspectRatio: 16 / 9,
                    child: _hasError
                        ? Container(
                            color: AppColors.bgMid,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text('🎬', style: TextStyle(fontSize: 48)),
                                const SizedBox(height: 10),
                                Text(
                                  'Video unavailable in this region',
                                  style: AppTextStyles.bodySmallBold.copyWith(color: AppColors.textSecondary),
                                ),
                                const SizedBox(height: 8),
                                ElevatedButton.icon(
                                  onPressed: () {
                                    _currentVideoIndex = 0;
                                    _startPlayingCurrent();
                                  },
                                  icon: const Icon(Icons.refresh, size: 16),
                                  label: const Text('Try Again'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: AppColors.coral,
                                    foregroundColor: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          )
                        : (_ytController != null
                            ? YoutubePlayer(
                                key: ValueKey('${_currentStory.id}_$_currentVideoIndex'),
                                controller: _ytController!,
                              )
                            : const Center(
                                child: CircularProgressIndicator(
                                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.gold),
                                ),
                              )),
                  ),
                ),
              ),

              const SizedBox(height: 12.0),

              // Playback Quick Controls Row (Play/Pause, Replay)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Replay button
                    IconButton(
                      onPressed: () async {
                        HapticUtil.light();
                        await _ytController?.seekTo(seconds: 0.0);
                        await _ytController?.playVideo();
                      },
                      icon: const Icon(Icons.replay_rounded, color: AppColors.textSecondary, size: 28.0),
                    ),
                    const SizedBox(width: 20.0),

                    // Play/Pause button
                    GestureDetector(
                      onTap: () {
                        HapticUtil.light();
                        if (_isPlaying) {
                          _ytController?.pauseVideo();
                        } else {
                          _ytController?.playVideo();
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 8.0),
                        decoration: BoxDecoration(
                          gradient: const LinearGradient(
                            colors: [Color(0xFFEF4444), Color(0xFFF59E0B)],
                          ),
                          borderRadius: BorderRadius.circular(20.0),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFEF4444).withOpacity(0.4),
                              blurRadius: 10.0,
                              offset: const Offset(0, 3),
                            ),
                          ],
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _isPlaying ? Icons.pause_rounded : Icons.play_arrow_rounded,
                              color: Colors.white,
                              size: 24.0,
                            ),
                            const SizedBox(width: 6.0),
                            Text(
                              _isPlaying ? "PAUSE" : "PLAY VIDEO",
                              style: const TextStyle(
                                fontFamily: 'FredokaOne',
                                color: Colors.white,
                                fontSize: 13.0,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10.0),

              // Title & Channel info
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _currentStory.title,
                      style: AppTextStyles.displaySmall.copyWith(
                        fontSize: 18.0,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4.0),
                    Row(
                      children: [
                        const Icon(Icons.verified_rounded, color: AppColors.skyBlue, size: 14.0),
                        const SizedBox(width: 4.0),
                        Text(
                          _currentStory.channel,
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textSecondary,
                            fontSize: 12.0,
                          ),
                        ),
                        const SizedBox(width: 12.0),
                        Text(
                          "⏱️ ${_currentStory.duration}",
                          style: AppTextStyles.bodySmall.copyWith(
                            color: AppColors.textMuted,
                            fontSize: 12.0,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10.0),
              const Divider(color: AppColors.borderLight, height: 1.0),

              // Related Stories & Rhymes List
              Padding(
                padding: const EdgeInsets.only(left: 20.0, top: 10.0, bottom: 6.0),
                child: Text(
                  "More Animated Stories & Poems 🍿",
                  style: AppTextStyles.bodyMediumBold.copyWith(
                    color: AppColors.purplePrimary,
                    fontSize: 14.0,
                  ),
                ),
              ),

              Expanded(
                child: ListView.builder(
                  physics: const BouncingScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 4.0),
                  itemCount: relatedStories.length,
                  itemBuilder: (ctx, i) {
                    final item = relatedStories[i];

                    return GestureDetector(
                      onTap: () => _playRelatedStory(item),
                      child: Container(
                        margin: const EdgeInsets.only(bottom: 10.0),
                        padding: const EdgeInsets.all(10.0),
                        decoration: BoxDecoration(
                          color: AppColors.bgMid,
                          borderRadius: BorderRadius.circular(16.0),
                          border: Border.all(color: AppColors.borderLight),
                          boxShadow: const [
                            BoxShadow(color: Color(0x06000000), blurRadius: 4, offset: Offset(0, 2)),
                          ],
                        ),
                        child: Row(
                          children: [
                            // Thumbnail
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12.0),
                              child: Stack(
                                alignment: Alignment.center,
                                children: [
                                  Image.network(
                                    item.thumbnailUrl,
                                    width: 90.0,
                                    height: 58.0,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, __, ___) => Container(
                                      width: 90.0,
                                      height: 58.0,
                                      color: AppColors.bgLight,
                                      child: Center(
                                        child: Text(item.emoji, style: const TextStyle(fontSize: 24.0)),
                                      ),
                                    ),
                                  ),
                                  Container(
                                    padding: const EdgeInsets.all(4.0),
                                    decoration: BoxDecoration(
                                      color: Colors.black.withOpacity(0.6),
                                      shape: BoxShape.circle,
                                    ),
                                    child: const Icon(
                                      Icons.play_arrow_rounded,
                                      color: Colors.white,
                                      size: 18.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12.0),

                            // Text details
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item.title,
                                    style: AppTextStyles.bodySmallBold.copyWith(
                                      color: AppColors.textPrimary,
                                      fontSize: 13.0,
                                    ),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: 4.0),
                                  Text(
                                    "${item.channel} • ${item.duration}",
                                    style: AppTextStyles.bodySmall.copyWith(
                                      color: AppColors.textSecondary,
                                      fontSize: 11.0,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:io';

import 'package:debateseason_frontend_v1/core/constants/de_colors.dart';
import 'package:debateseason_frontend_v1/core/constants/de_dimensions.dart';
import 'package:debateseason_frontend_v1/core/constants/de_fonts.dart';
import 'package:debateseason_frontend_v1/core/constants/de_gaps.dart';
import 'package:debateseason_frontend_v1/core/constants/de_icons.dart';
import 'package:debateseason_frontend_v1/core/routers/get_router_name.dart';
import 'package:debateseason_frontend_v1/features/profile/domain/entities/profile_entity.dart';
import 'package:debateseason_frontend_v1/features/profile/domain/type/image_type.dart';
import 'package:debateseason_frontend_v1/features/profile/presentation/view_models/profile_view_model.dart';
import 'package:debateseason_frontend_v1/features/profile/presentation/views/web_view_page.dart';
import 'package:debateseason_frontend_v1/features/profile/profile_constants.dart';
import 'package:debateseason_frontend_v1/utils/de_snack_bar.dart';
import 'package:debateseason_frontend_v1/widgets/import_de.dart';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:get/get.dart';
import 'package:url_launcher/url_launcher.dart';

class ProfileScreen extends GetView<ProfileViewModel> {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return DeScaffold(
      appBar: _appBar(),
      body: _body(),
    );
  }

  DeAppBar _appBar() {
    return DeAppBar(
      title: DeText(
        '프로필',
        style: DeFonts.header20B,
      ),
      isBack: false,
    );
  }

  Widget _body() {
    return SingleChildScrollView(
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
        child: Column(
          children: [
            Obx(() {
              final profile = controller.profile;

              return profile.when(
                loading: () {
                  return const Center(
                    child: DeProgressIndicator(),
                  );
                },
                success: (profile) {
                  return Column(
                    children: [
                      _myProfile(profile: profile),
                      DeGaps.v40,
                      _myCommunity(profile: profile),
                    ],
                  );
                },
                failure: (error) {
                  return Center(
                    child: DeText(
                      error,
                      style: DeFonts.body16Sb.copyWith(color: DeColors.red),
                    ),
                  );
                },
              );
            }),
            DeGaps.v40,
            _notification(),
            DeGaps.v40,
            _support(),
            DeGaps.v40,
            _terms(),
            DeGaps.v40,
            _account(),
          ],
        ),
      ),
    );
  }

  Widget _myProfile({required ProfileEntity profile}) {
    return Obx(() {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          controller.profile.when(
            loading: () {
              return SizedBox.shrink();
            },
            success: (profile) {
              return DeGestureDetector(
                onTap: () {
                  Get.toNamed(
                    GetRouterName.profileImage,
                    arguments: {
                      'is_modify_screen': true,
                      'profile_image': ImageType.fromEngName(
                        profile.profileImage,
                      ),
                    },
                  );
                },
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color:
                            ImageType.fromEngName(profile.profileImage).color,
                        borderRadius: BorderRadius.circular(50),
                      ),
                    ),
                    Positioned(
                      top: -2,
                      right: -2,
                      child: Container(
                        width: 24,
                        height: 24,
                        padding: EdgeInsets.all(4),
                        decoration: BoxDecoration(
                          color: DeColors.grey70,
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child:
                            SvgPicture.asset('assets/icons/ic_edit_grey10.svg'),
                      ),
                    ),
                  ],
                ),
              );
            },
            failure: (msg) {
              return SizedBox.shrink();
            },
          ),
          DeGaps.v8,
          DeText(
            profile.nickname,
            style: DeFonts.header28Sb,
          ),
          DeGaps.v16,
          DeGestureDetector(
            onTap: () {
              Get.toNamed(GetRouterName.profileInput, arguments: profile);
            },
            child: Container(
              padding: DeDimensions.padding10x5,
              decoration: BoxDecoration(
                color: DeColors.grey80,
                borderRadius: BorderRadius.circular(20),
              ),
              child: DeText(
                '프로필 수정',
                style: DeFonts.body14M,
              ),
            ),
          )
        ],
      );
    });
  }

  Widget _myCommunity({required ProfileEntity profile}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DeText(
          '내 소속 커뮤니티',
          style: DeFonts.header18Sb,
        ),
        DeGaps.v8,
        Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: DeCachedImage(
                profile.community.iconUrl,
                width: 44,
                height: 44,
              ),
            ),
            DeGaps.h12,
            DeText(
              profile.community.name,
              style: DeFonts.body16Sb,
            ),
          ],
        )
      ],
    );
  }

  Widget _notification() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DeText(
          '알림',
          style: DeFonts.header18Sb,
        ),
        DeGaps.v6,
        DeGestureDetector(
          onTap: () {
            Get.toNamed(GetRouterName.notificationSettings);
          },
          child: Padding(
            padding: DeDimensions.vertical12,
            child: Row(
              children: [
                DeText(
                  '토론방 알림 설정',
                  style: DeFonts.body16M.copyWith(color: DeColors.grey30),
                ),
                Spacer(),
                SvgPicture.asset(DeIcons.icArrowRightGrey50),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _support() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DeText(
          '고객 센터',
          style: DeFonts.header18Sb,
        ),
        DeGaps.v16,
        DeGestureDetector(
          onTap: () async {
            final Uri url = Uri.parse('https://pf.kakao.com/_SZNxln');
            if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
              throw '카카오채널 연결 실패';
            }
          },
          child: Row(
            children: [
              DeText(
                ProfileConstants.PROFILE_SUPPORT_EMAIL,
                style: DeFonts.body16M.copyWith(color: DeColors.grey30),
              ),
              Spacer(),
              SvgPicture.asset(DeIcons.icArrowRightGrey50),
            ],
          ),
        ),
      ],
    );
  }

  Widget _terms() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DeText(
          '법적 정보 및 정책',
          style: DeFonts.header18Sb,
        ),
        DeGaps.v6,
        DeGestureDetector(
          onTap: () {
            Get.toNamed(
              GetRouterName.profileTerms,
            );
          },
          child: Padding(
            padding: DeDimensions.vertical12,
            child: Row(
              children: [
                DeText(
                  '약관 및 개인정보 처리 동의',
                  style: DeFonts.body16M.copyWith(color: DeColors.grey30),
                ),
                Spacer(),
                SvgPicture.asset(DeIcons.icArrowRightGrey50),
              ],
            ),
          ),
        ),
        DeGestureDetector(
          onTap: () {
            Get.to(() => WebViewPage(
                  url:
                      'https://rosy-ocean.notion.site/1a9034a1724480dba1c3d5a0ce6b696e',
                  title: '개인정보 처리방침',
                ));
          },
          child: Padding(
            padding: DeDimensions.vertical12,
            child: Row(
              children: [
                DeText(
                  '개인정보 처리방침',
                  style: DeFonts.body16M.copyWith(color: DeColors.grey30),
                ),
                Spacer(),
                SvgPicture.asset(DeIcons.icArrowRightGrey50),
              ],
            ),
          ),
        ),
        DeGestureDetector(
          onTap: () {
            Get.to(() => WebViewPage(
                  url:
                      'https://rosy-ocean.notion.site/215034a1724480c9ab1bd9f8f691b408',
                  title: '커뮤니티 이용가이드',
                ));
          },
          child: Padding(
            padding: DeDimensions.vertical12,
            child: Row(
              children: [
                DeText(
                  '커뮤니티 이용가이드',
                  style: DeFonts.body16M.copyWith(color: DeColors.grey30),
                ),
                Spacer(),
                SvgPicture.asset(DeIcons.icArrowRightGrey50),
              ],
            ),
          ),
        ),
        DeGestureDetector(
          onTap: () {
            Get.to(() => WebViewPage(
                  url:
                      'https://rosy-ocean.notion.site/191034a1724480c291faf94db9e895ef',
                  title: '아동 안전 표준 정책',
                ));
          },
          child: Padding(
            padding: DeDimensions.vertical12,
            child: Row(
              children: [
                DeText(
                  '아동 안전 표준 정책',
                  style: DeFonts.body16M.copyWith(color: DeColors.grey30),
                ),
                Spacer(),
                SvgPicture.asset(DeIcons.icArrowRightGrey50),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _account() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DeText(
          '계정',
          style: DeFonts.header18Sb,
        ),
        DeGaps.v6,
        DeGestureDetector(
          onTap: () {
            DeDialog.show(
              dialogTitle: '로그아웃 하시겠습니까?',
              doneText: '로그아웃',
              cancelText: '취소',
              onTapDone: () {
                controller.postLogout().then((result) {
                  result.when(
                    loading: () {},
                    success: (_) {
                      controller.clearStorage();
                      if (Platform.isAndroid) {
                        controller.kakaoLogout().then((_) {
                          Get.offAllNamed(GetRouterName.auth);
                        });
                      } else {
                        Get.offAllNamed(GetRouterName.auth);
                      }
                      deSnackBar('로그아웃되었습니다.');
                    },
                    failure: (msg) {
                      deSnackBar(msg);
                    },
                  );
                });
              },
            );
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                DeText(
                  '로그아웃',
                  style: DeFonts.body16M.copyWith(color: DeColors.grey30),
                ),
                Spacer(),
                SvgPicture.asset(
                  DeIcons.icSignOutGrey50,
                  width: 20,
                  height: 20,
                ),
              ],
            ),
          ),
        ),
        DeGestureDetector(
          onTap: () {
            Get.toNamed(GetRouterName.profileWithdraw);
          },
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Row(
              children: [
                DeText(
                  '회원탈퇴',
                  style: DeFonts.body16M.copyWith(color: DeColors.grey30),
                ),
                Spacer(),
                SvgPicture.asset(
                  DeIcons.icSignOutGrey50,
                  width: 20,
                  height: 20,
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

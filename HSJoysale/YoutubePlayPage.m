////
////  YoutubePlayPage.m
////  HSJoysale
////
////  Created by HTS-Product on 23/07/19.
////  Copyright © 2019 Hitasoft. All rights reserved.
////
//
//#import "YoutubePlayPage.h"
//#import <youtube_ios_player_helper/YTPlayerView.h>
//
//@interface YoutubePlayPage ()<YTPlayerViewDelegate>
//
//@end
//
//@implementation YoutubePlayPage
//
//- (void)viewDidLoad {
//    [super viewDidLoad];
//    // Do any additional setup after loading the view from its nib.
//    [self initialSetup];
//}
//
//
//-(void) viewWillAppear:(BOOL)animated{
//    
//    [self.tabBarController.tabBar setHidden:YES];
//    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
//    [self setNeedsStatusBarAppearanceUpdate];
//    
//    if ([self.navigationController respondsToSelector:@selector(interactivePopGestureRecognizer)]) {
//        self.navigationController.interactivePopGestureRecognizer.enabled = NO;
//    }
//    [self.navigationController setNavigationBarHidden:NO];
//    [self barButtonFunction];
//    [super viewWillAppear:YES];
//}
//
//#pragma mark - config initia set up
//-(void)initialSetup{
//    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
//    self.view.backgroundColor = lineviewColor;
//    [self configDesign];
//}
//
//#pragma mark - Navigation Items
//
//-(void) barButtonFunction
//{
//
//    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
//    [leftNaviNaviButtonView setBackgroundColor:[UIColor clearColor]];
//    
//    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
//    if (isAboveiOSVersion7)
//    {
//        negativeSpacer.width = -20;
//    }
//    else
//    {
//        negativeSpacer.width = -10;
//    }
//    
//    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
//    [backBtn setBackgroundColor:clearcolor];
//    [backBtn setTag:1000];
//    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
//    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
//    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
//    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateHighlighted];
//    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
//    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
//    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
//    [leftNaviNaviButtonView addSubview:backBtn];
//    
//    UILabel * titleName = [[[UILabel alloc]init]autorelease];
//    [titleName setText:_itemName];
//    [titleName setTextColor:[UIColor whiteColor]];
//    [titleName setBackgroundColor:clearcolor];
//    [titleName setFont:[UIFont fontWithName:appFontRegular size:20]];
//    [titleName setFrame:CGRectMake(0,5,delegate.windowWidth,34)];
//    [titleName setTextAlignment:NSTextAlignmentCenter];
//    [leftNaviNaviButtonView addSubview:titleName];
//    
//    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
//    [leftNaviNaviButtonView release];
//}
//
//#pragma mark ButtonAction
//-(void) backBtnClicked{
//    [self.navigationController popViewControllerAnimated:YES];
//}
//
//-(void)configDesign{
//    NSURL * url = [NSURL URLWithString:self.video_link];
//    NSLog(@"video id %@",url.lastPathComponent);
//    _playerView.frame = CGRectMake(0, 0, delegate.windowWidth, 200);
//    [_playerView loadWithVideoId:url.lastPathComponent];
//    _playerView.delegate = self;
//    [self.view addSubview:_playerView];
//
//
//}
//
//- (void)playerViewDidBecomeReady:(YTPlayerView *)playerView{
//    NSLog(@"reay play video");
//    [_playerView playVideo];
//}
//- (void)playerView:(YTPlayerView *)playerView receivedError:(YTPlayerError)error{
//    NSLog(@"link error");
//
//}
//- (void)dealloc {
//    [_playerView release];
//    [super dealloc];
//}
//@end

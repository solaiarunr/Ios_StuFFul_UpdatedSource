//
//  OrderScrollPage.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 19/09/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import "OrderScrollPage.h"
#import "YSLContainerViewController.h"
#import "Myorder.h"
#import "Mysale.h"

@interface OrderScrollPage ()<YSLContainerViewControllerDelegate>

@end

@implementation OrderScrollPage

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    //Initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    //Appearance
    [UIApplication sharedApplication].statusBarHidden = NO;
    [delegate.tabViewControllerObj.tabBarController setHidesBottomBarWhenPushed:YES];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    
    //Functionality
    NSString *myorderStr=[delegate.languageDict objectForKey:@"myorders"];
    NSString *advStr=[delegate.languageDict objectForKey:@"mysales"];
    
    Myorder *myorderObj = [[[Myorder alloc]initWithNibName:@"Myorder" bundle:nil]autorelease];
    myorderObj.title=myorderStr;
    
    Mysale *mysaleObj = [[[Mysale alloc]initWithNibName:@"Mysale" bundle:nil]autorelease];
    mysaleObj.title=advStr;
    
    
    float statusHeight = [[UIApplication sharedApplication] statusBarFrame].size.height;
    float navigationHeight = self.navigationController.navigationBar.frame.size.height;
//    if ([delegate.languageSelected isEqualToString:@"Arabic"]) {
//        containerObj = [[YSLContainerViewController alloc]initWithControllers:@[mysaleObj,myorderObj]
//                                                                 topBarHeight:statusHeight + navigationHeight parentViewController:self vType:@"order"];
//    }else{
        containerObj = [[YSLContainerViewController alloc]initWithControllers:@[myorderObj,mysaleObj]
                                                                 topBarHeight:statusHeight + navigationHeight parentViewController:self vType:@"order"];
//    }
  
    containerObj.ysldelegate = self;
    if (is_iPhone5)
    {
        containerObj.menuItemFont = [UIFont fontWithName:appFontBold size:15];
    }
    else
    {
        containerObj.menuItemFont = [UIFont fontWithName:appFontBold size:15];
    }
    [containerObj.view setFrame:CGRectMake(0,0, delegate.windowWidth, delegate.windowHeight-60)];
    containerObj.menuItemSelectedTitleColor =AppThemeColor;
    containerObj.menuItemTitleColor=headercolor;
    containerObj.menuIndicatorColor=AppThemeColor;
    [self.view addSubview:containerObj.view];
    [self.view setBackgroundColor:BackGroundColor];

    [self barButtonFunction];
}

- (UIStatusBarStyle)preferredStatusBarStyle
{
    
    return UIStatusBarStyleDefault;
}
-(void) viewWillAppear:(BOOL)animated
{

    [self setNeedsStatusBarAppearanceUpdate];

    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    [self.navigationController setNavigationBarHidden:NO];
    [self.navigationController.view setBackgroundColor:whitecolor];

}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma mark - navigationbarView

-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:[UIColor whiteColor]];
    CALayer *bottomBorder = [CALayer layer];

          bottomBorder.frame = CGRectMake(-10.0f, 43.0f, leftNaviNaviButtonView.frame.size.width, 1.0f);

          bottomBorder.backgroundColor = navbor.CGColor;
            [leftNaviNaviButtonView.layer addSublayer:bottomBorder];
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -10;
    }
    
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:clearcolor];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnClicked) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    UIView * titleView = [[[UIView alloc]init]autorelease];
    [titleView setFrame:CGRectMake(50+[HSUtility adjustablePadding],0,delegate.windowWidth-100,44)];
    [titleView setBackgroundColor:[UIColor clearColor]];
    [leftNaviNaviButtonView addSubview:titleView];
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    [titleLabel setText:[delegate.languageDict objectForKey:@"myordersale"]];
    [titleLabel setTextColor:[UIColor blackColor]];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(0,0,titleView.frame.size.width,44)];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    [titleView addSubview:titleLabel];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
}

#pragma mark - back Button Clicked

-(void)backBtnClicked
{
    [self.navigationController popToRootViewControllerAnimated:YES];
}

- (void)containerViewItemIndex:(NSInteger)index currentController:(UIViewController *)controller
{
    [controller viewWillAppear:YES];
}


#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

@end

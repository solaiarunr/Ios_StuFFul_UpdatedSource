//
//  OrderScrollPage.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 19/09/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import "AddressScrollPage.h"
#import "YSLContainerViewController.h"
#import "AddEditAddress.h"
#import "AddPickupAddress.h"
#import "ShowAddress.h"
#import "AddEditPickupAddress.h"

@interface AddressScrollPage ()<YSLContainerViewControllerDelegate>

@end

@implementation AddressScrollPage

- (void)viewDidLoad
{
    [super viewDidLoad];
    
    //Initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    
    //Appearance
    [UIApplication sharedApplication].statusBarHidden = NO;
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    //[delegate.tabViewControllerObj.tabBarController setHidesBottomBarWhenPushed:YES];
    
    
    //Functionality
    NSString *myorderStr=[delegate.languageDict objectForKey:@"addressbook"];
    NSString *advStr=[delegate.languageDict objectForKey:@"pickupaddress"];
    
    AddEditAddress *myorderObj = [[[AddEditAddress alloc]initWithNibName:@"AddEditAddress" bundle:nil]autorelease];
    myorderObj.isFirst = true;
    NSMutableArray * newaddress = [[NSMutableArray alloc] init];
    
    if ([_checkaddres  isEqual: @"new"]){
        [myorderObj loadaddressValues:newaddress type:@"new" buynow:@"YES"];
    }else if ([_checkaddres  isEqual: @"newshow"]) {
        [myorderObj loadaddressValues:newaddress type:@"new" buynow:@"NO"];
    }else if ([_checkaddres  isEqual: @"selctaddres"]) {
        [myorderObj loadaddressValues:newaddress type:@"new" buynow:@"YES"];
    }
        
    myorderObj.title=myorderStr;
    
    AddPickupAddress *mysaleObj = [[[AddPickupAddress alloc]initWithNibName:@"AddPickupAddress" bundle:nil]autorelease];
//    AddEditPickupAddress *mysaleObj = [[[AddEditPickupAddress alloc]initWithNibName:@"AddEditPickupAddress" bundle:nil]autorelease];
    mysaleObj.isFirst= true;
    if ([_checkaddres  isEqual: @"new"]){
        [mysaleObj loadaddressValues:newaddress type:@"new" buynow:@"YES"];
    }else if ([_checkaddres  isEqual: @"newshow"]) {
        [mysaleObj loadaddressValues:newaddress type:@"new" buynow:@"NO"];
    }else if ([_checkaddres  isEqual: @"selctaddres"]) {
        [mysaleObj loadaddressValues:newaddress type:@"new" buynow:@"YES"];
    }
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
    
    [containerObj.view setFrame:CGRectMake(0,0, delegate.windowWidth, delegate.windowHeight)];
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

    [self.tabBarController.tabBar setHidden:YES];
    [self.navigationController setNavigationBarHidden:NO];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

//    self.hidesBottomBarWhenPushed = true;
    [self.view setFrame:CGRectMake(0,0,delegate.windowWidth,delegate.windowHeight+150)];
    [self.view release];

    [self setNeedsStatusBarAppearanceUpdate];
}


#pragma mark - Data parsing

//Load local data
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
    [titleLabel setText:[delegate.languageDict objectForKey:@"addressbook"]];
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
    [self.navigationController popViewControllerAnimated:YES];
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

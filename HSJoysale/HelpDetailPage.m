//
//  HelpDetailPage.m
//  HSJoysale
//
//  Created by HiatsoftMac1 on 29/07/16.
//  Copyright © 2016 Hitasoft. All rights reserved.
//

#import "HelpDetailPage.h"
#import "NSString+HTML.h"

@interface HelpDetailPage ()

@end

@implementation HelpDetailPage

#pragma  mark - View load

- (void)viewDidLoad {
    
    //class Initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];

    //Apperance
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    if (is_iPhoneX){
        [mainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-100)];

    }else{
        [mainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-60)];
    }
    [self.view addSubview:mainView];

    detailWebView = [[[WKWebView alloc] init] autorelease];
//    detailWebView.delegate = self;
    detailWebView.backgroundColor = whitecolor;
    [detailWebView setFrame:CGRectMake(0, 0, delegate.windowWidth,mainView.frame.size.height)];
    if ([self.viewType isEqualToString:@"insight"]) {
              NSString * htmlStr = [NSString stringWithFormat:@"<meta name=\"viewport\" content=\"initial-scale=1.0\" /> <div style=\"font-family: %@;text-align:justify;width:%f;word-wrap:break-word; font-size: %i\">%@</div>",
                                    appFontRegular,delegate.windowWidth-30,
                                    16,
                                    self.tipsContent];
              
              [detailWebView loadHTMLString:htmlStr baseURL:nil];
          }else{
              NSString * htmlStr = [NSString stringWithFormat:@"<meta name=\"viewport\" content=\"initial-scale=1.0\" /> <div style=\"font-family: %@;text-align:justify;width:%f;word-wrap:break-word; font-size: %i\">%@</div>",
                                    appFontRegular,delegate.windowWidth-30,
                                    16,
                                    [[helpContent objectAtIndex:0] objectForKey:@"page_content"]];
              [detailWebView loadHTMLString: htmlStr  baseURL:nil];
          }
    [detailWebView.scrollView setBounces:NO];
    [detailWebView.scrollView setBouncesZoom:NO];
    
    //Properties
    
    //Function Call
    [mainView addSubview:detailWebView];

    [self barButtonFunction];
    [super viewDidLoad];
}
#pragma mark - for backNavigation
- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldBeRequiredToFailByGestureRecognizer:(UIGestureRecognizer *)otherGestureRecognizer
{
    return YES;
}
#pragma barButtonFunctions
-(void) barButtonFunction
{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:[UIColor whiteColor]];
    UIBarButtonItem * negativeSpacer = [[[UIBarButtonItem alloc] initWithBarButtonSystemItem:UIBarButtonSystemItemFixedSpace target:nil action:nil]autorelease];
    CALayer *bottomBorder = [CALayer layer];

       bottomBorder.frame = CGRectMake(-10.0f, 43.0f, leftNaviNaviButtonView.frame.size.width, 1.0f);

       bottomBorder.backgroundColor = navbor.CGColor;
         [leftNaviNaviButtonView.layer addSublayer:bottomBorder];
    if (isAboveiOSVersion7)
    {
        negativeSpacer.width = -20;
    }
    else
    {
        negativeSpacer.width = -16;
    }
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn setBackgroundColor:[UIColor clearColor]];
    [backBtn setTag:1000];
    [backBtn setFrame:CGRectMake(0+[HSUtility adjustablePadding],2,45,40)];
    backBtn.imageEdgeInsets = UIEdgeInsetsMake(8, 0, 8, 0);
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateNormal];
    [backBtn setImage:[UIImage imageNamed:@"back_btn_login.png"] forState:UIControlStateHighlighted];
    [backBtn.imageView setContentMode:UIViewContentModeScaleAspectFit];
    [backBtn addTarget:self action:@selector(backBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [leftNaviNaviButtonView addSubview:backBtn];
    
    UILabel * titleLabel = [[[UILabel alloc]init]autorelease];
    if ([self.viewType isEqualToString:@"insight"]) {
        [titleLabel setText:[delegate.languageDict valueForKey:@"tips"]];
    }else{
        [titleLabel setText:[[helpContent objectAtIndex:0] objectForKey:@"page_name"]];
    }
    [titleLabel setTextColor:[UIColor blackColor]];
    [titleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [titleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],7,delegate.windowWidth-100,30)];
    [leftNaviNaviButtonView addSubview:titleLabel];
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}

#pragma mark- barButtonFunctions

-(void)backBtnTapped
{
    [self.navigationController popViewControllerAnimated:YES];
}


#pragma mark - LoadContent

-(void)loadcontent:(NSMutableArray *)helpcontent
{
    helpContent = [[NSMutableArray alloc] init];
    [helpContent addObject:helpcontent];
}


#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [mainView release];
    [super dealloc];
}
@end

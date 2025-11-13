//
//  safetyTips.m
//  HSJoysale
//
//  Created by Hitasoft on 05/03/18.
//  Copyright © 2018 Hitasoft. All rights reserved.
//

#import "safetyTips.h"
#import "NSString+HTML.h"


@interface safetyTips ()

@end

@implementation safetyTips

- (void)viewDidLoad {
    
    //class Initialization
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    
    //Apperance
    if (is_iPhoneX) {
        [mainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-120)];
    }else{
        [mainView setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-64)];
    }
    [self.view addSubview:mainView];
    [self.tabBarController.tabBar setHidden:YES];
    [delegate.tabViewControllerObj.tabBarController hideNewTabBar];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];

    
    detailWebView = [[[WKWebView alloc] init] autorelease];
//    detailWebView.delegate = self;
    [detailWebView setFrame:CGRectMake(0, 0, delegate.windowWidth,mainView.frame.size.height)];
    NSString * htmlStr = [NSString stringWithFormat:@"<meta name=\"viewport\" content=\"initial-scale=1.0\" /> <div style=\"font-family: %@;text-align:justify;width:%f;word-wrap:break-word; font-size: %i\">%@</div>",
                          appFontRegular,delegate.windowWidth-30,
                          16,
                          [helpContent objectAtIndex:0]];
    [detailWebView loadHTMLString:htmlStr  baseURL:nil];
    [detailWebView.scrollView setBounces:NO];
    [detailWebView.scrollView setBouncesZoom:NO];
    
    //Properties
    //[helpDetailTableview setFrame:CGRectMake(0, 0, delegate.windowWidth, delegate.windowHeight-64)];
    [detailWebView setBackgroundColor:whitecolor];
    [mainView setBackgroundColor:whitecolor];
    [self.view setBackgroundColor:whitecolor];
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
    [titleLabel setText:[delegate.languageDict objectForKey:@"safety_tips"]];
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

#pragma mark - TableViewDataSource

-(NSInteger)numberOfSectionsInTableView:(UITableView *)tableView
{
    return 1;
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath
{
    
    NSAttributedString *attributedString = [[NSAttributedString alloc]
                                            initWithData: [[helpContent objectAtIndex:indexPath.row]  dataUsingEncoding:NSUnicodeStringEncoding]
                                            options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                            documentAttributes: nil
                                            error: nil
                                            ];
    
    
    CGSize page_contentSuggestionSize = [delegate.sizeMakeClass lableSuggetionSize:[NSString stringWithFormat:@"%@",attributedString] font:[UIFont fontWithName:appFontRegular size:16] lableWidth:delegate.windowWidth-20 lableHeight:FLT_MAX];
    
    return page_contentSuggestionSize.height;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section
{
    return 1;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath
{
    static NSString *cellIdentifier = @"cellIdentifier";
    
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (cell == nil)
    {
        cell = [[[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault
                                       reuseIdentifier:cellIdentifier] autorelease];
    }
    [[cell.contentView subviews] makeObjectsPerformSelector:@selector(removeFromSuperview)];
    cell.accessoryType = UITableViewCellAccessoryNone;
    [cell setSelectionStyle:UITableViewCellSelectionStyleNone];
    
    UIView * contentview = [[[UIView alloc]init]autorelease];
    [contentview setBackgroundColor:clearcolor];
    [contentview setFrame:CGRectMake(0,0,delegate.windowWidth,50)];
    
    NSAttributedString *attributedString = [[NSAttributedString alloc]
                                            initWithData: [[helpContent objectAtIndex:indexPath.row] dataUsingEncoding:NSUnicodeStringEncoding]
                                            options: @{ NSDocumentTypeDocumentAttribute: NSHTMLTextDocumentType }
                                            documentAttributes: nil
                                            error: nil
                                            ];
    
    
    
    NSString * page_content = [NSString stringWithFormat:@"%@",attributedString];
    page_content = [self convertHTML:page_content];
    CGSize page_contentSuggestionSize = [delegate.sizeMakeClass lableSuggetionSize:page_content font:[UIFont fontWithName:appFontRegular size:16] lableWidth:delegate.windowWidth-20 lableHeight:FLT_MAX];
    
    
    UITextView * contentTxtView = [[[UITextView alloc]init]autorelease];
    [contentTxtView setFrame:CGRectMake(10,0,delegate.windowWidth-20,page_contentSuggestionSize.height+20)];
    [contentTxtView setBackgroundColor:clearcolor];
    //    [contentTxtView setFont:[UIFont fontWithName:appFontRegular size:16]];
    contentTxtView.editable = NO;
    contentTxtView.dataDetectorTypes = UIDataDetectorTypeAll;
    [contentTxtView setTextColor:headercolor];
    [contentTxtView setTextAlignment:NSTextAlignmentLeft];
    [contentTxtView setAttributedText:attributedString];
    
    if([delegate.languageSelected isEqualToString:@"Arabic"]){
        [contentTxtView setTextAlignment:NSTextAlignmentRight];
    }
    
    [contentview addSubview:contentTxtView];
    [cell.contentView addSubview:contentview];
    [cell.contentView setBackgroundColor:[UIColor clearColor]];
    [cell setBackgroundColor:[UIColor clearColor]];
    
    return cell;
}

- (BOOL)textView:(UITextView *)textView shouldInteractWithURL:(NSURL *)URL inRange:(NSRange)characterRange
{
    return true;
}

#pragma mark TableViewDelegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
}

#pragma mark - LoadContent

-(void)loadcontent:(NSMutableArray *)helpcontent
{
    helpContent = [[NSMutableArray alloc] init];
    [helpContent addObject:helpcontent];
}

#pragma mark - Convert HTML to string format

-(NSString *)convertHTML:(NSString *)html
{
    NSScanner *myScanner;
    NSString *text = nil;
    myScanner = [NSScanner scannerWithString:html];
    while ([myScanner isAtEnd] == NO) {
        [myScanner scanUpToString:@"<" intoString:NULL] ;
        [myScanner scanUpToString:@">" intoString:&text] ;
        html = [html stringByReplacingOccurrencesOfString:[NSString stringWithFormat:@"%@>", text] withString:@" "];
    }
    html = [html stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceAndNewlineCharacterSet]];
    NSString *decodedString = [html stringByDecodingHTMLEntities];
    return decodedString;
}

#pragma  mark - Dealloc and memory Warning

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
}

- (void)dealloc {
    [mainView release];
    [helpDetailTableview release];
    [super dealloc];
}
@end

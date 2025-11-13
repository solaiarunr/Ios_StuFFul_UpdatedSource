//
//  WriteReviewPage.m
//  HSJoysale
//
//  Created by BTMani on 21/01/17.
//  Copyright © 2017 Hitasoft. All rights reserved.
//

#import "WriteReviewPage.h"
#import "AppDelegate.h"
#import "OrderScrollPage.h"
@interface WriteReviewPage ()

@end

@implementation WriteReviewPage
@synthesize multiColorLoader;
- (void)viewDidLoad
{
    [super viewDidLoad];
    delegate = (AppDelegate*)[[UIApplication sharedApplication]delegate];
    [self settingFrameandDesign];
    [self settingTextForPage];
    [self barButtonFunction];
    [self loadingIndicator];
    [[UITextField appearance] setTintColor:headercolor];
    [delegate.tabViewControllerObj.tabBarController.bannerView_1 setHidden:YES];
    // Do any additional setup after loading the view from its nib.
}
-(void) reviewDetails:(NSMutableArray*)reviewArray editflag:(BOOL)editflag
{
    reviewDetailArray = [[NSMutableArray alloc]initWithCapacity:0];
    [reviewDetailArray addObjectsFromArray:reviewArray];
    revieweditflag = editflag;
    
}
-(void) settingFrameandDesign
{
    [titleLabel setFrame:CGRectMake((delegate.windowWidth-260)/2,70,260,30)];
    [describtionLabel setFrame:CGRectMake((delegate.windowWidth-280)/2,titleLabel.frame.size.height+titleLabel.frame.origin.y,280,50)];
    [ratingView setFrame:CGRectMake((delegate.windowWidth-200)/2,describtionLabel.frame.size.height+describtionLabel.frame.origin.y+5,200,30)];
    
    [titleHeaderLabel setFrame:CGRectMake(15,ratingView.frame.size.height+ratingView.frame.origin.y+25,100,30)];
    [titleTextView setFrame:CGRectMake(10,titleHeaderLabel.frame.size.height+titleHeaderLabel.frame.origin.y,delegate.windowWidth-20,30)];
    [reviewHeaderLabel setFrame:CGRectMake(15,titleTextView.frame.size.height+titleTextView.frame.origin.y,100,30)];
    [reviewTextView setFrame:CGRectMake(10,reviewHeaderLabel.frame.size.height+reviewHeaderLabel.frame.origin.y,delegate.windowWidth-20,70)];
    
    [submitButton setFrame:CGRectMake(10,reviewTextView.frame.size.height+reviewTextView.frame.origin.y+10,delegate.windowWidth-20,45)];
    [submitButton setBackgroundColor:AppThemeColor];
    [submitButton setTitle:[delegate.languageDict objectForKey:@"submit"] forState:UIControlStateNormal];
    submitButton.titleLabel.font = ButtonFont;
    submitButton.layer.masksToBounds=YES;
    submitButton.layer.cornerRadius=4;
    [submitButton setTitleColor:whitecolor forState:UIControlStateNormal];
    [submitButton setTitleColor:whitecolor forState:UIControlStateSelected];

    
    [titleLabel setFont:[UIFont fontWithName:appFontBold size:25]];
    [describtionLabel setFont:[UIFont fontWithName:appFontRegular size:16]];
    [titleLabel setTextColor:headercolor];
    [describtionLabel setTextColor:headercolor];
    
    [titleHeaderLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
    [titleHeaderLabel setTextColor:headercolor];

    [reviewHeaderLabel setFont:[UIFont fontWithName:appFontRegular size:14]];
    [reviewHeaderLabel setTextColor:headercolor];
    
    titleTextView.textColor = headercolor;
    [titleTextView setFont:[UIFont fontWithName:appFontRegular size:16]];
    
    
    reviewTextView.textColor = headercolor;
    [reviewTextView setFont:[UIFont fontWithName:appFontRegular size:16]];

    [titleTextView setTag:10];
    [reviewTextView setTag:11];

    
    [titleLabel setTextAlignment:NSTextAlignmentCenter];
    [describtionLabel setTextAlignment:NSTextAlignmentCenter];

    ratingView.delegate = self;
    ratingView.emptySelectedImage = [[UIImage imageNamed:@"StarEmpty"] ez_tintedImageWithColor:AppThemeColor];
    ratingView.fullSelectedImage = [[UIImage imageNamed:@"StarFull.png"] ez_tintedImageWithColor:AppThemeColor];
    ratingView.contentMode = UIViewContentModeScaleAspectFill;
    ratingView.maxRating = 5;
    ratingView.minRating = 0;
    if (revieweditflag)
    {
        ratingView.rating = [[reviewDetailArray objectAtIndex:3]floatValue];
        [titleTextView setText:[reviewDetailArray objectAtIndex:4]];
        [reviewTextView setText:[reviewDetailArray objectAtIndex:5]];

    }
    else
    {
        ratingView.rating = 0.0;

    }
    ratingView.editable = YES;
    ratingView.halfRatings = YES;
    ratingView.floatRatings = NO;
    
    UIView *linebottomBorder = [UIView new];
    
    [linebottomBorder setFrame:CGRectMake(5,titleTextView.frame.size.height - 1.0f,titleTextView.frame.size.width-5, 1)];
    
    linebottomBorder.backgroundColor = lineviewColor;
    [titleTextView addSubview:linebottomBorder];
    
    UIView *reviewbottomBorder = [UIView new];
    
    [reviewbottomBorder setFrame:CGRectMake(5,reviewTextView.frame.size.height - 1.0f,reviewTextView.frame.size.width-5, 1)];
    reviewbottomBorder.backgroundColor = lineviewColor;
    [reviewTextView addSubview:reviewbottomBorder];



}
-(void) settingTextForPage
{
    [titleLabel setText:[delegate.languageDict objectForKey:@"Write a review"]];
    [describtionLabel setText:[delegate.languageDict objectForKey:@"Review and rating based on the experience"]];
    [titleHeaderLabel setText:[delegate.languageDict objectForKey:@"title"]];
    [reviewHeaderLabel setText:[delegate.languageDict objectForKey:@"review"]];

    [describtionLabel setNumberOfLines:0];
    
}


-(void) barButtonFunction{
    UIView * leftNaviNaviButtonView = [[UIView alloc] initWithFrame:CGRectMake(0, 0,delegate.windowWidth, 44)];
    [leftNaviNaviButtonView setBackgroundColor:AppThemeColor];
    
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
    
    UILabel * navtitleLabel = [[[UILabel alloc]init]autorelease];
    [navtitleLabel setText:[delegate.languageDict objectForKey:@"review"]];
    [navtitleLabel setTextColor:[UIColor whiteColor]];
    [navtitleLabel setBackgroundColor:clearcolor];
    [navtitleLabel setFont:[UIFont fontWithName:appFontRegular size:20]];
    [navtitleLabel setFrame:CGRectMake(50+[HSUtility adjustablePadding],5,delegate.windowWidth-100,34)];
    [navtitleLabel setTextAlignment:NSTextAlignmentCenter];
    [leftNaviNaviButtonView addSubview:navtitleLabel];

    
    [self.navigationItem setLeftBarButtonItems:[NSArray arrayWithObjects:negativeSpacer,[[[UIBarButtonItem alloc] initWithCustomView:leftNaviNaviButtonView]autorelease], nil]];
    [leftNaviNaviButtonView release];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - TPFloatRatingViewDelegate

- (void)floatRatingView:(TPFloatRatingView *)ratingView ratingDidChange:(CGFloat)rating
{
    [reviewDetailArray replaceObjectAtIndex:3 withObject:[NSString stringWithFormat:@"%.1f",rating]];
}

- (void)floatRatingView:(TPFloatRatingView *)ratingView continuousRating:(CGFloat)rating
{
    
}
#pragma mark TextviewDelegate
-(void)textViewDidEndEditing:(UITextView *)textView
{
    if (textView.tag==10)
    {
        [reviewDetailArray replaceObjectAtIndex:4 withObject:textView.text];
    }
    else if (textView.tag==11)
    {
        [reviewDetailArray replaceObjectAtIndex:5 withObject:textView.text];
    }
}
- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range
 replacementText:(NSString *)text
{
    
    if ([text isEqualToString:@"\n"]) {
        
        [textView resignFirstResponder];
        // Return FALSE so that the final '\n' character doesn't get added
        return NO;
    }
    // For any other character return TRUE so that the text gets added to the view
    return YES;
}

-(void)backBtnClicked
{
    [self.navigationController popViewControllerAnimated:YES];
}

-(void) proxyCalling
{
//    -(void)updatereview:(NSString *)api_username :(NSString *)api_password :(NSString *)user_id :(NSString *)seller_id :(NSString *)review_id :(NSString *)rating :(NSString *)review_title :(NSString *)review_des :(NSString *)order_id ;
    
        NSMutableURLRequest *urlRequest = [[NSMutableURLRequest alloc]init];
        NSString *urlString = [NSString stringWithFormat:@"%@updatereview",restSiteURL];
        NSURL *url = [NSURL URLWithString:urlString];
        NSString *userUpdate =[NSString stringWithFormat:@"%@&user_id=%@&seller_id=%@&review_id=%@&rating=%@&review_title=%@&review_des=%@&order_id=%@",restAuth,[reviewDetailArray objectAtIndex:0],[reviewDetailArray objectAtIndex:1],[reviewDetailArray objectAtIndex:2],[reviewDetailArray objectAtIndex:3],[reviewDetailArray objectAtIndex:4],[reviewDetailArray objectAtIndex:5],[reviewDetailArray objectAtIndex:6]];
        
        //create the Method "GET" or "POST"
        [urlRequest setHTTPMethod:@"POST"];
        [urlRequest setURL:url];
        //Convert the String to Data
        NSData *data1 = [userUpdate dataUsingEncoding:NSUTF8StringEncoding];
        
        //Apply the data to the body
        [urlRequest setHTTPBody:data1];
        
        NSURLSession *session = [NSURLSession sharedSession];
        NSURLSessionDataTask *dataTask = [session dataTaskWithRequest:urlRequest completionHandler:^(NSData *data, NSURLResponse *response, NSError *error) {
            if(data!=nil){
                NSError *parseError = nil;
                NSDictionary *responseDictionary = [NSJSONSerialization JSONObjectWithData:data options:0 error:&parseError];
                NSMutableDictionary *dict = [[NSMutableDictionary alloc]init];
                [dict addEntriesFromDictionary:responseDictionary];
                if ([[[dict objectForKey:@"status"]uppercaseString]isEqualToString:@"TRUE"])
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        [dict addEntriesFromDictionary: [delegate.defensiveClassObj myreviewPasrsing:dict]];

                    OrderScrollPage * OrderScrollPageObj = [[OrderScrollPage alloc]init];
                    [self.navigationController pushViewController:OrderScrollPageObj animated:YES];
                    [OrderScrollPageObj release];
                    });
                }else if([[responseDictionary objectForKey:@"status"]isEqualToString:@"error"]){
                    [HSUtility adminDisable];
                }else
                {
                    dispatch_async(dispatch_get_main_queue(), ^{
                    [self performSelectorOnMainThread:@selector(stopLoading) withObject:nil waitUntilDone:YES];
                    });
                }
            }
        }];
        [dataTask resume];
    
}


#pragma mark - Loading Progresswheel Initialize

-(void) loadingIndicator
{
    multiColorLoader=[[BLMultiColorLoader alloc]init];
    multiColorLoader.lineWidth = 4.0;
    multiColorLoader.colorArray = [NSArray arrayWithObjects:AppThemeColor, nil];
    [multiColorLoader setFrame:CGRectMake((delegate.windowWidth/2)-15, (delegate.windowHeight-150)/2, 30, 30)];
    [multiColorLoader startAnimation];
    [self.view addSubview:multiColorLoader];
    [multiColorLoader setHidden:YES];
    [multiColorLoader stopAnimation];
}
-(void) startLoadig
{
    [multiColorLoader setHidden:NO];
    [multiColorLoader startAnimation];
}
-(void) stopLoading
{
    [multiColorLoader setHidden:YES];
    [multiColorLoader stopAnimation];
    
}

-(void)submitButtonTapped:(id)sender
{
    
    [titleTextView resignFirstResponder];
    [reviewTextView resignFirstResponder];
    if (titleTextView.text.length!=0&&reviewTextView.text.length!=0&&ratingView.rating!=0)
    {
        [self proxyCalling];

    }
    else if(ratingView.rating==0)
    {
        UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"] message:[delegate.languageDict objectForKey:@"Rating star should not be empty"] preferredStyle: UIAlertControllerStyleAlert];
        UIAlertAction *alertAction = [UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                              style: UIAlertActionStyleDestructive
                                                            handler: ^(UIAlertAction *action) {
                                                            }];
        [controller addAction: alertAction];
        [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];
        
    }
    else
    {
        UIAlertController *controller = [UIAlertController alertControllerWithTitle:[delegate.languageDict objectForKey:@"error"] message:[delegate.languageDict objectForKey:@"Please enter some message"] preferredStyle: UIAlertControllerStyleAlert];
        UIAlertAction *alertAction = [UIAlertAction actionWithTitle:[delegate.languageDict objectForKey:@"ok"]
                                                              style: UIAlertActionStyleDestructive
                                                            handler: ^(UIAlertAction *action) {
                                                            }];
        [controller addAction: alertAction];
        [self.view.window.rootViewController presentViewController: controller animated: YES completion: nil];

    }
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end

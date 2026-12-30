package com.example.ca;

import android.app.Activity;
import android.os.Bundle;
import android.widget.Button;
import android.widget.EditText;
import android.widget.LinearLayout;
import android.widget.TextView;

public class Main extends Activity {
  @Override
  protected void onCreate(Bundle state) {
    super.onCreate(state);
    LinearLayout box = new LinearLayout(this);
    box.setOrientation(LinearLayout.VERTICAL);
    EditText name = new EditText(this);
    name.setHint("Your name");
    Button greet = new Button(this);
    greet.setText("Greet");
    TextView out = new TextView(this);
    out.setTextSize(32);
    greet.setOnClickListener(v -> out.setText("Hello " + name.getText()));
    box.addView(name);
    box.addView(greet);
    box.addView(out);
    setContentView(box);
  }
}

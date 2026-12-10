/*
 * Strawberry Music Player
 * Copyright 2026, Jonas Kvinge <jonas@jkvinge.net>
 *
 * Strawberry is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 3 of the License, or
 * (at your option) any later version.
 *
 * Strawberry is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with Strawberry.  If not, see <http://www.gnu.org/licenses/>.
 *
 */

#ifndef PLUGINHOST_H
#define PLUGINHOST_H

#include "config.h"

#include <QHash>
#include <QString>

#include "strawberryplugin.h"

class Application;
class MainWindow;
class QMenu;
class QDockWidget;
class QWidget;

/**
 * Implementation of StrawberryPluginHost handed to every plugin at startup.
 *
 * The class is a thin, ABI-stable facade over Application/MainWindow: a plugin
 * DLL only sees the virtual functions declared in strawberryplugin.h and never
 * has to link against Strawberry itself.
 */
class PluginHostImpl : public StrawberryPluginHost {
 public:
  PluginHostImpl(Application *app, MainWindow *window);
  ~PluginHostImpl() override;

  QMainWindow *main_window() override;
  StrawberryTrackInfo CurrentTrack() const override;
  qint64 PositionMs() const override;
  bool IsPlaying() const override;
  void SeekToMs(const qint64 position_ms) override;
  QMenu *AddMenu(const QString &title) override;
  QDockWidget *AddDockWidget(const QString &title, QWidget *content, Qt::DockWidgetArea area) override;
  void RemoveDockWidget(QDockWidget *dock) override;
  QString DataDirectory() const override;
  QString ApplicationDirectory() const override;

 private:
  Application *app_;
  MainWindow *window_;
  QHash<QString, QMenu *> menus_;
};

#endif  // PLUGINHOST_H

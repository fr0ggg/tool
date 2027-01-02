-- BOCCA DI LEONE (stella Q, summon): la pianta che morde chi le passa vicino resta. In piu' fa il gioco
-- vero della bocca di leone: due foglie le strizzano le guance, "STRIZZ!", e il fiore spalanca la bocca,
-- "AAAAH!" (il cerchio sotto il nemico avvisa). Poi lo stelo si allunga come una molla fino a lui e la
-- bocca si chiude di scatto, "CIAK!". Lo scuote di qua e di la' come un cucciolo col giocattolo,
-- "GRRR!", e alla fine lo lancia per aria: "SPUTA... NO, VOLA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local LEAF = Color3.fromRGB(70, 160, 60)
	local GOLD = Color3.fromRGB(255, 205, 50)
	local FUCHSIA = Color3.fromRGB(230, 60, 150)

	local function snap(me, t, rec)
		if rec.boccaBusy or not (me.model and me.model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		rec.boccaBusy = true
		local item = rec.item
		local k = S.mul(item)
		local cA = item.colors[1] or GOLD
		local cB = item.colors[2] or FUCHSIA
		local c = G.fxColor(item.fx, cB)
		local L = 3
		S.hold(me, 2.8)
		local top = S.cf(me.model).Position + UP * (S.height(me.model) * 0.8)
		local P = S.ground(G.pos(t))
		local st = { open = 0, reach = 0, pinch = 1, wob = 0, to = P + UP * 2.5, on = true }
		local stem = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.6, 0.6), color = LEAF, mat = "Grass", life = L })
		local upper = S.part({ size = Vector3.new(2.2, 0.7, 2.4), color = cA, life = L })
		local lower = S.part({ size = Vector3.new(2.2, 0.7, 2.4), color = cB, life = L })
		local leafL = S.part({ size = Vector3.new(0.3, 1.8, 1.2), color = LEAF, mat = "Grass", life = L })
		local leafR = S.part({ size = Vector3.new(0.3, 1.8, 1.2), color = LEAF, mat = "Grass", life = L })
		S.loop(function(dt, tt)
			if not (st.on and upper.Parent) then
				return false
			end
			local d = st.to - top
			if d.Magnitude < 0.1 then
				d = Vector3.new(0, 0, -1)
			end
			local side = Vector3.new(-d.Unit.Z, 0, d.Unit.X)
			local H = top:Lerp(st.to, st.reach) + side * math.sin(tt * 30) * st.wob
			local len = math.max(0.6, (H - top).Magnitude)
			stem.Size = Vector3.new(len, 0.6, 0.6)
			stem.CFrame = CFrame.lookAt((top + H) / 2, H) * CFrame.Angles(0, math.pi / 2, 0)
			local F = CFrame.lookAt(H, H + Vector3.new(d.X, 0, d.Z))
			upper.CFrame = F * CFrame.new(0, 0.4, -0.8) * CFrame.Angles(st.open * 0.9, 0, 0) * CFrame.new(0, 0, -0.6)
			lower.CFrame = F * CFrame.new(0, -0.4, -0.8) * CFrame.Angles(-st.open * 0.6, 0, 0) * CFrame.new(0, 0, -0.6)
			leafL.CFrame = F * CFrame.new(1.3 + st.pinch, 0, -0.6)
			leafR.CFrame = F * CFrame.new(-1.3 - st.pinch, 0, -0.6)
			return true
		end, L)
		S.say(top + UP * 2, "STRIZZ!", LEAF, 0.6)
		S.anim(0.3, function(a)
			st.pinch = 1 - a
			st.open = S.ease.back(a)
		end)
		S.warn(P, 3, 0.8, c)
		S.seq({
			{ 0.35, function()
				S.say(upper, "AAAAH!", cB, 0.5)
			end },
			{ 0.55, function()
				S.anim(0.25, function(a)
					st.reach = S.ease.out(a)
				end)
			end },
			{ 0.8, function()
				st.open = 0
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 6, { tx = "CIAK!", c = cA, size = 1.2 })
				local _, list = S.hit(me, P, 3, 6 * k, { knock = 0, stun = 1, fx = item.fx, bag = rec })
				st.caught = list[1] and list[1].u
				st.wob = 0.8
				S.say(upper, "GRRR!", cB, 0.6)
				S.warn(P, 3.6, 0.8, c)
			end },
			{ 1.3, function()
				if st.caught and st.caught.alive then
					S.hitOne(me, st.caught, 2 * k, { knock = 0, fx = item.fx, bag = rec })
				end
			end },
			{ 1.6, function()
				st.wob = 0
				st.open = 1
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 7, { tx = "SPUTA... NO, VOLA!", c = cA, size = 1 })
				S.show("props", P + UP * 3, { mode = "wedge", c = cA, c2 = cB, n = 8, size = 0.4 })
				S.hit(me, P, 3.6, 6 * k, { knock = 18, up = 28, fx = item.fx, bag = rec })
				S.anim(0.4, function(a)
					st.reach = 1 - a
				end)
			end },
			{ 2.3, function()
				st.on = false
				S.fade(stem, 0.3)
				S.fade(upper, 0.3)
				S.fade(lower, 0.3)
				S.fade(leafL, 0.3)
				S.fade(leafR, 0.3)
				rec.boccaBusy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 26,
				pause = 2.6,
				next = G.now() + 0.6,
				fn = function(me, t)
					return snap(me, t, rec)
				end,
			}
		end,
	}
end

-- IPPOCAMPO (stella I, cavalcatura): il cavallo con la coda di pesce galoppa e spruzza come sempre, ma ogni
-- tanto si impenna ("HIIII-BLUB!") e apre il CONCORSO DI SALTO: fra lui e il nemico si alzano due onde
-- come ostacoli. Le salta una dopo l'altra ("HOP!") e ogni onda, appena superata, si infrange in avanti;
-- l'ultimo salto finisce di zoccoli sul nemico (cerchio blu = avviso): "SPLASH!" e la giuria alza un "10!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WATER = Color3.fromRGB(60, 170, 230)
	local FOAM = Color3.fromRGB(230, 250, 255)
	local GOLD = Color3.fromRGB(255, 210, 70)

	local function show(me, t, rec)
		local model = me.model
		if me.jumping or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, WATER)
		me.jumping = true
		S.hold(me, 3)
		local O = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(O, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local L = P - d * 1.5
		me.facing = d
		local W = { O:Lerp(L, 0.33), O:Lerp(L, 0.66) }
		local waves = {}
		for i = 1, 2 do
			local w = S.part({ shape = "Cylinder", size = Vector3.new(7, 3.4, 3.4), color = c, mat = "Glass", transp = 0.35, life = 3,
				cf = S.face(W[i] - UP * 2, d) })
			local f = S.part({ size = Vector3.new(7.2, 0.4, 0.8), color = FOAM, neon = true, life = 3, cf = S.face(W[i] - UP * 2, d) })
			waves[i] = { w = w, f = f, tip = 0 }
		end
		local function putWave(i, rise)
			local wv = waves[i]
			if wv.w.Parent then
				local base = S.face(W[i] + UP * (-2 + 2.2 * rise), d) * CFrame.Angles(-wv.tip, 0, 0)
				wv.w.CFrame = base
				wv.f.CFrame = base * CFrame.new(0, 1.7, 0)
			end
		end
		-- si impenna
		S.pose(model, "LegFL", CFrame.Angles(math.rad(-70), 0, 0), 0.25)
		S.pose(model, "LegFR", CFrame.Angles(math.rad(-70), 0, 0), 0.25)
		S.pose(model, "Tail", CFrame.Angles(math.rad(40), 0, 0), 0.25)
		S.say(model, "HIIII-BLUB!", FOAM, 0.8)
		S.anim(0.35, function(a)
			putWave(1, S.ease.back(a))
			putWave(2, S.ease.back(a))
		end)
		G.after(0.5, function()
			S.pose(model, "LegFL", CFrame.new(), 0.2)
			S.pose(model, "LegFR", CFrame.new(), 0.2)
			S.pose(model, "Tail", CFrame.new(), 0.2)
			if me.alive and S.alive(rec) then
				S.fx("line", { c = c, from = O + UP * 0.2, to = L + UP * 0.2, w = 0.5 })
				S.warn(L, 4, 1.75, c)
				S.warn(W[1] + d * 3, 3.5, 0.6, FOAM)
				S.warn(W[2] + d * 3, 3.5, 1.15, FOAM)
				S.say(L + UP * 6, "CONCORSO DI SALTO!", GOLD, 0.9)
			end
		end, "ippocampo impennata")
		-- tre salti: due onde e poi il nemico
		local pts = { O, W[1] + d * 2.5, W[2] + d * 2.5, L }
		local hop = 0
		local function crash(i)
			local wv = waves[i]
			local at = W[i] + d * 3
			S.anim(0.25, function(a)
				wv.tip = a * 1.4
				putWave(i, 1 - a * 0.6)
			end, function()
				S.fade(wv.w, 0.3)
				S.fade(wv.f, 0.3)
			end)
			S.fx("geyser", { c = c, pos = at, r = 3 })
			S.show("label", at + UP * 5, { tx = "HOP!", c = FOAM, size = 0.9 })
			S.hit(me, at, 3.5, 4 * k, { knock = 20, fx = item.fx, bag = rec })
		end
		G.after(0.6, function()
			if not (me.alive and S.alive(rec)) then
				return
			end
			S.anim(1.65, function(a)
				if not me.alive then
					return
				end
				local h = math.min(2, math.floor(a * 3))
				local f = a * 3 - h
				if h > hop then
					hop = h
					crash(h)
				end
				me.pos = S.ground(pts[h + 1]:Lerp(pts[h + 2], f))
				me.facing = d
				me.hover = 6 * 4 * f * (1 - f)
			end, function()
				me.hover = 0
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.fx("geyser", { c = c, pos = L, r = 4 })
				S.shake(L, 1)
				S.show("label", L + UP * 5, { tx = "SPLASH!", c = FOAM, size = 1.3 })
				S.show("props", L + UP, { mode = "ball", c = c, c2 = FOAM, n = 10, size = 0.5 })
				S.hit(me, L, 4, 9 * k, { knock = 28, up = 12, fx = item.fx, bag = rec })
				G.after(0.35, function()
					S.show("label", L + UP * 9, { tx = "10!", c = GOLD, size = 1.4 })
					S.show("confetti", L + UP * 6, { c = GOLD, c2 = FOAM, n = 10 })
				end, "ippocampo giuria")
			end)
		end, "ippocampo salti")
		G.after(3, function()
			me.jumping = nil
		end, "ippocampo fine")
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 3,
				next = G.now() + 0.6,
				fn = function(me, t)
					return show(me, t, rec)
				end,
			}
		end,
	}
end

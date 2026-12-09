-- CAMION FRIGORIFERO (stella Q, mount): la scia gelata resta. Ogni tanto il camion si ferma e accanto al
-- nemico spunta un TERMOMETRO gigante: la colonnina rossa scende, "4 GRADI...", "-5...", "-18!", mentre la
-- brina gli si stringe attorno (il cerchio e' l'avviso). A -18 resta chiuso in un cubetto di ghiaccio:
-- "SURGELATO!". Poi sul tetto del camion la ventola del frigo gira a tutta, "VRRRUUUM!", e la folata fa
-- scivolare via il cubetto come un disco sul ghiaccio: "CATENA DEL FREDDO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(235, 245, 255)
	local ICE = Color3.fromRGB(170, 225, 255)
	local MERC = Color3.fromRGB(230, 40, 40)
	local TEMPS = { { 0.35, "4 GRADI...", 1 }, { 0.75, "-5...", 0.55 }, { 1.15, "-18!", 0.15 } }

	local function chill(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cW = item.colors[1] or Color3.fromRGB(245, 245, 250)
		local cI = item.colors[2] or ICE
		local c = G.fxColor(item.fx, cI)
		S.hold(me, 3)
		local h = S.height(model)
		local A = S.ground(me.pos)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(A, P)
		if d.Magnitude < 0.1 then
			d = me.facing or Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 3
		local T = S.ground(P + side * 4)
		local bulb = S.part({ shape = "Ball", size = Vector3.new(1.8, 1.8, 1.8), color = MERC, cf = CFrame.new(T + UP * 0.9), life = L })
		local tube = S.part({ size = Vector3.new(1, 7, 1), color = GLASS, mat = "Glass", transp = 0.5, cf = CFrame.new(T + UP * 5), life = L })
		local col = S.part({ size = Vector3.new(0.5, 1, 0.5), color = MERC, neon = true, life = L })
		local fan = S.part({ shape = "Cylinder", size = Vector3.new(0.6, 3, 3), color = cW, mat = "Metal", life = L })
		local blade = S.part({ size = Vector3.new(0.3, 2.8, 0.5), color = Color3.fromRGB(90, 95, 105), mat = "Metal", life = L })
		local st = { lvl = 1.3, fan = 0, ang = 0 }
		S.loop(function(dt)
			if not col.Parent then
				return false
			end
			local hh = 6.6 * st.lvl
			col.Size = Vector3.new(0.5, math.max(0.1, hh), 0.5)
			col.CFrame = CFrame.new(T + UP * (1.6 + hh / 2))
			if model.Parent then
				st.ang = st.ang + st.fan * dt
				local top = S.cf(model) * CFrame.new(0, h + 0.4, 0)
				fan.CFrame = top * CFrame.Angles(0, 0, math.pi / 2)
				blade.CFrame = top * CFrame.new(0, 0.4, 0) * CFrame.Angles(0, st.ang, 0) * CFrame.Angles(0, 0, math.pi / 2)
			end
			return S.alive(rec) and me.alive
		end, L)
		S.say(model, "BRRR!", cI, 0.5)
		S.warn(P, 4, 1.15, c)
		for i = 1, #TEMPS do
			local tp = TEMPS[i]
			G.after(tp[1], function()
				local l0 = st.lvl
				S.anim(0.3, function(a)
					st.lvl = l0 + (tp[3] - l0) * a
				end)
				S.show("label", T + UP * (9 + i * 0.4), { tx = tp[2], c = (i == 3) and cI or cW, size = 0.7 + i * 0.15 })
				S.show("sparkle", P + UP, { c = cI, n = 3 + i * 2 })
			end, "frigo termometro")
		end
		local cube = nil
		S.seq({
			{ 1.2, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				cube = S.part({ size = Vector3.new(5, 6, 5), color = cI, mat = "Glass", transp = 0.4, cf = CFrame.new(P + UP * 3), life = 2 })
				S.show("label", P + UP * 8, { tx = "SURGELATO!", c = cI, size = 1.1 })
				S.hit(me, P, 4, 5 * k, { knock = 0, freeze = 1, fx = item.fx, bag = rec })
				S.warn(P, 4.5, 0.75, c)
			end },
			{ 1.45, function()
				st.fan = 30
				S.say(fan, "VRRRUUUM!", cW, 0.6)
				S.show("smoke", A + UP * (h + 1), { c = cI, n = 5 })
			end },
			{ 1.95, function()
				if not (S.alive(rec) and me.alive) then
					return
				end
				S.show("label", P + UP * 9, { tx = "CATENA DEL FREDDO!", c = c, size = 1.1 })
				local list = S.targets(me.team, P, 4.5)
				for i = 1, #list do
					S.hitOne(me, list[i].u, 8 * k, { knock = 30, slow = 1.5, fx = item.fx, bag = rec })
				end
				if cube and cube.Parent then
					local from = cube.Position
					S.anim(0.6, function(a)
						if cube.Parent then
							cube.CFrame = CFrame.new(from + d * 12 * S.ease.out(a)) * CFrame.Angles(0, a * 6, 0)
						end
					end, function()
						if cube.Parent then
							S.show("props", cube.Position, { mode = "cube", c = cI, n = 8 })
							S.say(cube, "CRACK!", cI, 0.4)
							S.fade(cube, 0.3)
						end
					end)
				end
			end },
			{ 2.4, function()
				st.fan = 6
				S.fade(bulb, 0.3)
				S.fade(tube, 0.3)
				S.fade(col, 0.3)
			end },
			{ 2.6, function()
				S.fade(fan, 0.3)
				S.fade(blade, 0.3)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			if not u.model then
				return
			end
			u.special = {
				every = 6.5,
				range = 28,
				pause = 3,
				next = G.now() + 0.4,
				fn = function(me, t)
					return chill(me, t, rec)
				end,
			}
		end,
	}
end

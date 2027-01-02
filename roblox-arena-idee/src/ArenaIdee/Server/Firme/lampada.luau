-- LAMPADA (stella J, beam): la luce sparata negli occhi resta. Al primo colpo e poi ogni quarto il PARALUME
-- si stacca dalla lampada e vola dritto in testa al nemico (cerchio d'avviso dove atterra): "PARALUME!".
-- Adesso lui e' una lampada a stelo! Dal paralume pende la catenella, che si tira da sola: "CLIC...
-- CLIC... CLIC!", la lampadina si accende a scatti e ogni lampo lo abbaglia; all'ultimo "FLASH!" e' stordito.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SHADE = Color3.fromRGB(235, 215, 170)
	local BULB = Color3.fromRGB(255, 245, 180)
	local GOLD = Color3.fromRGB(220, 180, 70)

	local function shadeOn(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local cS = item.colors[1] or SHADE
		local c = G.fxColor(item.fx, BULB)
		local P = S.ground(G.pos(e))
		local L = 3
		local shade = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 3.4, 3.4), color = cS, mat = "Fabric", life = L })
		local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.25, 3.7, 3.7), color = item.colors[2] or GOLD, life = L })
		local bulb = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = BULB, transp = 0.5, life = L })
		local chain = S.part({ size = Vector3.new(0.1, 1.6, 0.1), color = GOLD, mat = "Metal", life = L })
		local knob = S.part({ shape = "Ball", size = Vector3.new(0.35, 0.35, 0.35), color = GOLD, mat = "Metal", life = L })
		local st = { pos = (G.muzzle and G.muzzle(u)) or (u.root.Position + UP * 2), pull = 0, wearer = nil }
		S.loop(function(dt, t)
			if not shade.Parent then
				return false
			end
			if st.wearer and st.wearer.alive then
				st.pos = G.pos(st.wearer) + UP * 2.4
			end
			local cf = CFrame.new(st.pos) * CFrame.Angles(0, t * 0.6, 0)
			shade.CFrame = cf * CFrame.Angles(0, 0, math.pi / 2)
			rim.CFrame = cf * CFrame.new(0, -0.85, 0) * CFrame.Angles(0, 0, math.pi / 2)
			bulb.CFrame = cf * CFrame.new(0, -0.6, 0)
			local sway = math.sin(t * 6) * 0.25
			local top = cf * CFrame.new(1.2, -0.9, 0)
			chain.CFrame = top * CFrame.Angles(0, 0, sway) * CFrame.new(0, -0.8 - st.pull, 0)
			knob.CFrame = top * CFrame.Angles(0, 0, sway) * CFrame.new(0, -1.65 - st.pull * 2, 0)
			return true
		end, L)
		S.say(u.model, "PARALUME!", cS, 0.8)
		S.warn(P, 3, 0.75, c)
		local from = st.pos
		S.anim(0.7, function(a)
			st.pos = from:Lerp(P + UP * 5.9, a) + UP * (6 * a * (1 - a))
		end, function()
			if not u.alive then
				return
			end
			local tp = G.pos(e)
			if e.alive and Vector3.new(tp.X - P.X, 0, tp.Z - P.Z).Magnitude <= 3.5 then
				st.wearer = e
				S.show("label", P + UP * 7, { tx = "PLOP!", c = cS, size = 1 })
			else
				st.pos = P + UP * 1.2
				S.say(P + UP * 3, "MANCATO?", cS, 0.6)
			end
			S.hit(u, P, 3, 3 * k, { knock = 0, fx = item.fx, bag = w })
		end)
		local function click(i)
			if not (u.alive and shade.Parent) then
				return
			end
			local last = i == 3
			S.anim(0.12, function(a)
				st.pull = math.sin(a * math.pi) * 0.5
			end)
			local pos = st.pos - UP * 0.6
			S.show("label", pos + UP * 4, { tx = last and "FLASH!" or "CLIC!", c = last and c or GOLD, size = last and 1.4 or 0.8 })
			bulb.Transparency = 0
			bulb.Material = Enum.Material.Neon
			S.flash(pos, c, last and 9 or 5)
			if last then
				S.show("flash", pos, { c = c })
			end
			S.hit(u, S.ground(pos), 3.2, (last and 6 or 3) * k, { knock = last and 10 or 0, stun = last and 1 or nil, fx = item.fx, bag = w })
			G.after(0.12, function()
				if bulb.Parent then
					bulb.Material = Enum.Material.SmoothPlastic
					bulb.Transparency = 0.5
				end
			end, "lampada clic")
		end
		S.seq({
			{ 1.25, function() click(1) end },
			{ 1.6, function() click(2) end },
			{ 1.95, function() click(3) end },
			{ 2.4, function()
				st.wearer = nil
				S.fade(shade, 0.4)
				S.fade(rim, 0.4)
				S.fade(bulb, 0.4)
				S.fade(chain, 0.4)
				S.fade(knob, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.paraBusy or 0) then
				return
			end
			w.paraBusy = G.now() + 2.6
			shadeOn(ps, item, w)
		end,
	}
end

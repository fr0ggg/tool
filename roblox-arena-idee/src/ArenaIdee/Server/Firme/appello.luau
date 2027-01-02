-- APPELLO (stella M, force): chiami i nomi e i nemici corrono da te come sempre. Al primo appello e poi ogni
-- quattro, sopra di te si apre il quaderno delle presenze: "CHI C'E' OGGI?". Sotto il nemico si accende il
-- cerchio e da terra spunta una MANONA che si alza dritta, "PRESENTE!", sbalzandolo in aria. Poi la mano
-- saluta tutta contenta, "BATTI CINQUE!", e gli molla un cinque gigante che lo spedisce lontano: "CIAK!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLOVE = Color3.fromRGB(250, 250, 250)
	local BOOK = Color3.fromRGB(40, 90, 200)
	local FX = { -0.95, -0.32, 0.32, 0.95 }

	local function rollcall(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 50)
		if not e then
			return
		end
		w.callBusy = G.now() + 3.4
		local k = S.mul(item)
		local cB = item.colors[1] or BOOK
		local cH = item.colors[2] or GLOVE
		local c = G.fxColor(item.fx, Color3.fromRGB(90, 170, 255))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 3.3
		local pages = {
			S.part({ size = Vector3.new(1.6, 0.12, 2.2), color = cB, life = L }),
			S.part({ size = Vector3.new(1.6, 0.12, 2.2), color = cB, life = L }),
		}
		local palm = S.part({ size = Vector3.new(2.6, 3, 0.9), color = cH, life = L })
		local fingers = {}
		for i = 1, 4 do
			fingers[i] = S.part({ size = Vector3.new(0.55, 2, 0.6), color = cH, life = L })
		end
		local thumb = S.part({ size = Vector3.new(0.6, 1.6, 0.6), color = cH, life = L })
		local st = { y = -7, tilt = 0, wave = 0, open = 0 }
		S.loop(function(dt, t)
			if not palm.Parent then
				return false
			end
			local T = G.pos(u) + UP * 5.5
			local bc = S.face(T, d)
			pages[1].CFrame = bc * CFrame.Angles(0, 0, st.open) * CFrame.new(-0.8, 0, 0)
			pages[2].CFrame = bc * CFrame.Angles(0, 0, -st.open) * CFrame.new(0.8, 0, 0)
			local H = S.face(P + UP * st.y, -d) * CFrame.Angles(st.tilt, 0, 0) * CFrame.Angles(0, 0, st.wave * math.sin(t * 10))
			palm.CFrame = H * CFrame.new(0, 1.5, 0)
			for i = 1, 4 do
				fingers[i].CFrame = H * CFrame.new(FX[i], 4, 0)
			end
			thumb.CFrame = H * CFrame.new(1.6, 2, 0) * CFrame.Angles(0, 0, -0.6)
			return true
		end, L)
		S.anim(0.3, function(a)
			st.open = 0.5 * a
		end)
		S.say(G.pos(u) + UP * 7.5, "CHI C'E' OGGI?", cB, 0.8)
		S.warn(P, 3, 0.9, c)
		S.show("glyphs", P + UP * 5, { tx = "?", c = c, n = 4 })
		S.seq({
			{ 0.9, function()
				if not u.alive then
					return
				end
				S.anim(0.18, function(a)
					st.y = -7 + 7 * S.ease.back(a)
				end)
				S.show("label", P + UP * 8, { tx = "PRESENTE!", c = cH, size = 1.3 })
				S.hit(u, P, 3, 5 * k, { knock = 0, up = 22, fx = item.fx, bag = w })
			end },
			{ 1.3, function()
				st.wave = 0.35
				S.say(palm, "BATTI CINQUE!", c, 0.7)
				S.warn(P, 4.5, 0.75, c)
			end },
			{ 2.05, function()
				if not u.alive then
					return
				end
				st.wave = 0
				S.anim(0.15, function(a)
					st.tilt = 1.5 * a
				end)
				S.show("label", P + UP * 6, { tx = "CIAK!", c = c, size = 1.4 })
				S.show("sparkle", P + UP * 3, { c = cH, n = 10 })
				S.shake(P, 0.4)
				S.hit(u, P, 4.5, 7 * k, { knock = 28, up = 6, fx = item.fx, bag = w })
			end },
			{ 2.5, function()
				S.show("label", G.pos(u) + UP * 7, { tx = "TUTTI PRESENTI!", c = cB, size = 0.9 })
				S.anim(0.4, function(a)
					st.y = -7 * a
					st.open = 0.5 * (1 - a)
				end)
			end },
			{ 2.95, function()
				for _, p in ipairs({ pages[1], pages[2], palm, thumb, fingers[1], fingers[2], fingers[3], fingers[4] }) do
					S.fade(p, 0.3)
				end
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.callBusy or 0) then
				return
			end
			rollcall(ps, item, w)
		end,
	}
end

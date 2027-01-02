-- CASSETTA DELLA POSTA (stella J, sparo): le lettere a raffica restano. Al primo colpo e poi ogni quarto
-- ti si alza accanto la bandierina rossa, "HAI POSTA!", e una busta gigante vola sopra il nemico. La
-- linguetta si apre (cerchio d'avviso) e ne esce una BOLLETTA lunghissima che gli si srotola addosso a
-- fisarmonica: "BOLLETTA!", e lui resta stecchito dallo spavento. Poi la busta gli cala in testa: "RECAPITATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(250, 248, 238)
	local RED = Color3.fromRGB(220, 40, 40)
	local INK = Color3.fromRGB(60, 70, 120)

	local function deliver(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 45)
		if not e then
			return
		end
		local k = S.mul(item)
		local red = item.colors[1] or RED
		local c = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(255, 210, 60))
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local side = Vector3.new(-d.Z, 0, d.X)
		local L = 2.5
		-- la bandierina accanto a te
		local stick = S.part({ size = Vector3.new(0.2, 2.4, 0.2), color = Color3.fromRGB(60, 60, 60), life = 1.2 })
		local flag = S.part({ size = Vector3.new(0.1, 0.8, 1.1), color = red, life = 1.2 })
		local fb = G.pos(u) + side * 2
		S.anim(0.3, function(a)
			local cf = S.face(fb, d) * CFrame.Angles(-1.4 * (1 - S.ease.back(a)), 0, 0)
			if stick.Parent then
				stick.CFrame = cf * CFrame.new(0, 1.2, 0)
				flag.CFrame = cf * CFrame.new(0, 2, -0.55)
			end
		end)
		S.say(u.model, "HAI POSTA!", red, 0.8)
		-- la busta e la linguetta
		local env = S.part({ size = Vector3.new(5, 0.35, 3.4), color = PAPER, mat = "Fabric", life = L })
		local flap = S.part({ shape = "Wedge", size = Vector3.new(5, 0.2, 1.8), color = item.colors[3] or Color3.fromRGB(235, 230, 215), life = L })
		local seal = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 0.8, 0.8), color = red, life = L })
		local st = { pos = G.pos(u) + UP * 3, flap = 0, tilt = 0 }
		local H = 9
		S.loop(function(dt, t)
			if not env.Parent then
				return false
			end
			local cf = S.face(st.pos, d) * CFrame.Angles(st.tilt, 0, math.sin(t * 7) * 0.08)
			env.CFrame = cf
			local hinge = cf * CFrame.new(0, 0.2, 1.7) * CFrame.Angles(-st.flap, 0, 0)
			flap.CFrame = hinge * CFrame.new(0, 0, -0.9) * CFrame.Angles(0, math.pi, math.pi)
			seal.CFrame = hinge * CFrame.new(0, 0.12, -1.2) * CFrame.Angles(0, 0, math.pi / 2)
			return true
		end, L)
		local from = st.pos
		S.anim(0.45, function(a)
			st.pos = from:Lerp(P + UP * H, S.ease.out(a)) + UP * (5 * a * (1 - a))
		end)
		local strips = {}
		S.seq({
			{ 0.45, function()
				if not (u.alive and env.Parent) then
					return
				end
				S.warn(P, 3, 0.7, c)
				S.anim(0.25, function(a)
					st.flap = 2.4 * S.ease.back(a)
				end)
				-- la bolletta si srotola a fisarmonica fino a terra
				for i = 1, 4 do
					G.after(0.08 * i, function()
						if not env.Parent then
							return
						end
						local seg = (H - 1) / 4
						local y = H - 0.5 - seg * (i - 0.5)
						local s = S.part({ size = Vector3.new(2.6, seg + 0.3, 0.08), color = PAPER, life = 1.4,
							cf = S.face(P + UP * y, d) * CFrame.Angles((i % 2 == 0) and 0.35 or -0.35, 0, 0) })
						strips[#strips + 1] = s
						local ln = S.part({ size = Vector3.new(1.8, 0.15, 0.1), color = INK, life = 1.4,
							cf = s.CFrame * CFrame.new(0, 0, -0.06) })
						strips[#strips + 1] = ln
					end, "posta striscia")
				end
			end },
			{ 1.15, function()
				if not u.alive then
					return
				end
				S.show("label", P + UP * 7, { tx = "BOLLETTA!", c = red, size = 1.2 })
				S.say(P + UP * 4.5, tostring(math.random(300, 999)) .. ",99", INK, 0.8)
				S.hit(u, P, 3, 4 * k, { knock = 0, stun = 0.8, fx = item.fx, bag = w })
				for i = 1, #strips do
					S.fade(strips[i], 0.6)
				end
			end },
			{ 1.3, function()
				if not (u.alive and env.Parent) then
					return
				end
				S.warn(P, 3.2, 0.6, red)
				local p0 = st.pos
				S.anim(0.3, function(a)
					st.flap = 2.4 * (1 - a)
					st.pos = p0 + UP * (2 * a)
				end)
			end },
			{ 1.9, function()
				if not (u.alive and env.Parent) then
					return
				end
				local p0 = st.pos
				S.anim(0.12, function(a)
					st.pos = p0:Lerp(P + UP * 0.5, a * a)
				end, function()
					if not u.alive then
						return
					end
					S.show("label", P + UP * 6, { tx = "RECAPITATO!", c = c, size = 1.3 })
					S.fx("poof", { c = PAPER, pos = P + UP, r = 3 })
					S.hit(u, P, 3.2, 7 * k, { knock = 18, fx = item.fx, bag = w })
					S.fade(env, 0.4)
					S.fade(flap, 0.4)
					S.fade(seal, 0.4)
				end)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.postaBusy or 0) then
				return
			end
			w.postaBusy = G.now() + 2.5
			deliver(ps, item, w)
		end,
	}
end

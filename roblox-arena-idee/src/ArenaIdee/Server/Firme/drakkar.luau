-- DRAKKAR (stella H, cavalcatura): la nave lunga carica all'assalto come sempre. Ogni tanto si ferma e
-- l'equipaggio grida "TERRA! TERRA!": sotto il nemico, in mezzo a un anello d'acqua, spunta un ISOLOTTO
-- d'erba che lo solleva (il cerchio e' l'avviso). Dalla nave vola la bandiera e si pianta in cima: "E'
-- NOSTRA!"... ma l'isolotto apre un occhio: era una BALENA addormentata! "CHI MI HA PUNTO?": dietro spunta
-- la coda, fa una spazzata, "SCIAFF!", che lo spedisce lontano, e la balena si rituffa: "BLUB".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(200, 40, 40)
	local WHITE = Color3.fromRGB(240, 235, 220)
	local WOOD = Color3.fromRGB(120, 80, 45)
	local GRASS = Color3.fromRGB(95, 160, 70)
	local WHALE = Color3.fromRGB(70, 95, 130)
	local SEA = Color3.fromRGB(60, 140, 220)

	local function land(me, t, rec)
		local model = me.model
		if me.busy or not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local wood = item.colors[1] or WOOD
		local red = item.colors[2] or RED
		local c = G.fxColor(item.fx, red)
		local h = S.height(model)
		me.busy = true
		S.hold(me, 2.7)
		local M = G.pos(me)
		local P = S.ground(G.pos(t))
		local d = G.flatDir(M, P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		me.facing = d
		local L = 3.2
		local ring = S.part({ shape = "Cylinder", size = Vector3.new(0.2, 1, 1), color = SEA, transp = 0.3, life = L })
		local hump = S.part({ shape = "Ball", size = Vector3.new(7, 3.4, 6), color = GRASS, mat = "Grass", life = L })
		local eye = S.part({ shape = "Ball", size = Vector3.new(1.1, 1.1, 1.1), color = WHITE, life = L, transp = 1 })
		local pupil = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = Color3.new(0, 0, 0), life = L, transp = 1 })
		local stalk = S.part({ size = Vector3.new(1.2, 3, 1.2), color = WHALE, life = L })
		local flukes = {
			S.part({ shape = "Wedge", size = Vector3.new(0.4, 1.4, 2.6), color = WHALE, life = L }),
			S.part({ shape = "Wedge", size = Vector3.new(0.4, 1.4, 2.6), color = WHALE, life = L }),
		}
		-- rise = quanto e' fuori l'isolotto, tail = coda fuori (0..1), sweep = angolo della spazzata
		local st = { rise = 0, r = 0.5, tail = 0, sweep = -1.2, look = 0 }
		S.loop(function()
			if not (hump.Parent and model.Parent) then
				return false
			end
			ring.Size = Vector3.new(0.2, st.r * 2, st.r * 2)
			ring.CFrame = CFrame.new(P + UP * 0.1) * CFrame.Angles(0, 0, math.pi / 2)
			local top = P + UP * (-1.7 + 2.2 * st.rise)
			local F = S.face(top, -d)
			hump.CFrame = F
			eye.CFrame = F * CFrame.new(1.6, 0.6, -2.4)
			pupil.CFrame = F * CFrame.new(1.6 + st.look * 0.15, 0.6, -2.85)
			-- la coda spunta dietro la gobba e spazza attorno all'isolotto
			local T = CFrame.new(P) * CFrame.Angles(0, st.sweep, 0) * CFrame.new(0, 0, 4.5)
			local base = T * CFrame.new(0, -3 + 4.2 * st.tail, 0)
			stalk.CFrame = base
			flukes[1].CFrame = base * CFrame.new(0, 1.7, -1) * CFrame.Angles(0, 0, 0.5) * CFrame.Angles(math.pi / 2, 0, 0)
			flukes[2].CFrame = base * CFrame.new(0, 1.7, 1) * CFrame.Angles(0, 0, -0.5) * CFrame.Angles(-math.pi / 2, 0, 0)
			return true
		end, L)
		S.say(model, "TERRA! TERRA!", wood, 0.6)
		S.warn(P, 4.5, 0.6, c)
		S.anim(0.3, function(a)
			st.r = 0.5 + 5 * S.ease.out(a)
		end)
		local flag
		S.seq({
			{ 0.4, function()
				S.anim(0.25, function(a)
					st.rise = S.ease.back(a)
				end)
			end },
			{ 0.6, function()
				if me.alive and S.alive(rec) then
					S.hit(me, P, 4.5, 3 * k, { knock = 0, up = 8, fx = item.fx, bag = rec })
				end
				-- la bandiera vola dalla nave e si pianta in cima
				local from = S.ground(M) + d * 3 + UP * (h + 1)
				flag = S.part({ size = Vector3.new(0.25, 3, 0.25), color = wood, mat = "Wood", life = L - 0.6, cf = CFrame.new(from) })
				local cloth = S.part({ size = Vector3.new(0.1, 1.2, 1.8), color = red, life = L - 0.6, cf = CFrame.new(from) })
				local to = P + UP * 2.6
				S.anim(0.4, function(a)
					local p = from:Lerp(to, a) + UP * math.sin(a * math.pi) * 4
					flag.CFrame = CFrame.new(p)
					cloth.CFrame = CFrame.new(p + UP * 0.8) * CFrame.new(0, 0, -0.9)
				end, function()
					S.say(model, "E' NOSTRA!", red, 0.6)
				end)
				S.fade(cloth, 0.3)
			end },
			{ 1.25, function()
				eye.Transparency = 0
				pupil.Transparency = 0
				S.show("glyphs", P + UP * 4, { tx = "?", c = WHITE, n = 3, mode = "burst" })
				S.anim(0.3, function(a)
					st.look = math.sin(a * math.pi * 2)
				end)
				if t.alive then
					P = S.ground(G.pos(t))
				end
				S.warn(P, 5.5, 0.85, c)
			end },
			{ 1.55, function()
				S.say(hump, "CHI MI HA PUNTO?", WHALE, 0.7)
				S.anim(0.3, function(a)
					st.tail = S.ease.back(a)
				end)
			end },
			{ 1.95, function()
				S.anim(0.2, function(a)
					st.sweep = -1.2 + 2.6 * a
				end, function()
					if not (me.alive and S.alive(rec)) then
						return
					end
					S.show("label", P + UP * 6, { tx = "SCIAFF!", c = WHITE, size = 1.4 })
					S.show("props", P + UP, { mode = "ball", c = SEA, n = 8, size = 0.4 })
					S.shake(P, 0.4)
					S.hit(me, P, 5.5, 9 * k, { knock = 32, up = 12, stun = 0.4, fx = item.fx, bag = rec })
				end)
			end },
			{ 2.4, function()
				S.show("label", P + UP * 3, { tx = "BLUB", c = SEA, size = 0.9 })
				S.anim(0.4, function(a)
					st.rise = 1 - a
					st.tail = 1 - a
					st.r = 5.5 * (1 - a)
				end, function()
					for _, p in ipairs({ ring, hump, eye, pupil, stalk, flukes[1], flukes[2] }) do
						S.remove(p)
					end
				end)
				if flag and flag.Parent then
					S.fade(flag, 0.3)
				end
				if model.Parent then
					S.say(model, "...NON ERA UN'ISOLA!", red, 0.6)
				end
				me.busy = nil
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 7,
				range = 30,
				pause = 2.5,
				next = G.now() + 0.6,
				fn = function(me, t)
					return land(me, t, rec)
				end,
			}
		end,
	}
end

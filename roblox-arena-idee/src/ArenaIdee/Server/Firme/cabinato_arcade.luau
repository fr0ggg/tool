-- CABINATO ARCADE (stella I, sradica): strappi il cabinato dal pavimento e lo scagli ad arco sul nemico
-- ("CRASH!"). Atterra in piedi, lo schermo lampeggia "NUOVO RECORD!" e dalla fessura esce un nastro di
-- biglietti premio che gli gira attorno a spirale e lo impacchetta (resta appiccicato). Poi "TILT!": il
-- cabinato traballa e gli crolla addosso a faccia in giu', con una scarica elettrica dallo schermo.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local TICKET = { Color3.fromRGB(255, 225, 120), Color3.fromRGB(255, 160, 190) }
	local BTN = Color3.fromRGB(255, 70, 90)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local k = S.mul(item)
			local s = math.clamp(item.size or 1, 0.8, 1.4)
			local body = item.colors[1] or Color3.fromRGB(25, 25, 35)
			local neon = G.fxColor(item.fx, item.colors[2] or Color3.fromRGB(60, 160, 255))
			local fwd = dir or S.dir(u, rec.ps.aim)
			-- il cabinato: pezzi con la loro posizione rispetto alla base (davanti = -Z)
			local spec = {
				{ Vector3.new(3.6, 6.5, 3), Vector3.new(0, 3.25, 0), body },
				{ Vector3.new(3, 2.4, 0.2), Vector3.new(0, 4.7, -1.55), neon, true },
				{ Vector3.new(3.6, 0.9, 0.4), Vector3.new(0, 6.2, -1.4), neon, true },
				{ Vector3.new(3.6, 0.5, 1.4), Vector3.new(0, 3.1, -2), body },
				{ Vector3.new(0.2, 0.8, 0.2), Vector3.new(-0.8, 3.7, -2.1), Color3.new(0.1, 0.1, 0.1) },
				{ Vector3.new(0.6, 0.6, 0.6), Vector3.new(-0.8, 4.1, -2.1), BTN, false, "Ball" },
				{ Vector3.new(0.45, 0.45, 0.45), Vector3.new(0.5, 3.4, -2.1), neon, true, "Ball" },
				{ Vector3.new(0.45, 0.45, 0.45), Vector3.new(1.2, 3.4, -2.1), BTN, true, "Ball" },
			}
			local parts = {}
			for i = 1, #spec do
				local p = spec[i]
				parts[i] = S.part({ size = p[1] * s, color = p[3], neon = p[4], shape = p[5], life = 4.2 })
			end
			local function put(cf)
				for i = 1, #spec do
					if parts[i].Parent then
						parts[i].CFrame = cf * CFrame.new(spec[i][2] * s)
					end
				end
			end
			local function tilt(base, a)
				return base * CFrame.new(0, 0, -1.5 * s) * CFrame.Angles(-a, 0, 0) * CFrame.new(0, 0, 1.5 * s)
			end
			local A = S.ground(G.pos(u) + fwd * 5)
			S.fx("uproot", { pos = A, r = 4 })
			S.say(u.model, "STRAPPO!", neon, 0.6)
			S.anim(0.3, function(a)
				put(S.face(A + UP * (3 * S.ease.out(a) - 3), -fwd))
			end)
			local st = {}
			S.seq({
				{ 0.3, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 55)
					local T = S.ground(e and G.pos(e) or (G.pos(u) + fwd * 18))
					local d = G.flatDir(G.pos(u), T)
					if d.Magnitude < 0.5 then
						d = fwd
					end
					local L = S.ground(T + d * 1.5)
					st.T, st.d, st.L = T, d, L
					S.warn(L, 5.5, 0.8, neon)
					local from = A
					S.anim(0.8, function(a)
						local p = from:Lerp(L, a) + UP * (14 * 4 * a * (1 - a))
						put(S.face(p + UP * 3.2 * s, -d) * CFrame.Angles(a * math.pi * 2, 0, 0) * CFrame.new(0, -3.2 * s, 0))
					end)
				end },
				{ 1.1, function()
					if not (st.L and S.alive(rec) and u.alive) then
						return
					end
					st.base = S.face(st.L, -st.d)
					put(st.base)
					S.fx("quake", { pos = st.L, r = 6 })
					S.show("label", st.L + UP * 9, { tx = "CRASH!", c = neon, size = 1.2 })
					S.hit(u, st.L, 5.5, 5 * k, { knock = 16, fx = item.fx, bag = rec })
				end },
				-- nuovo record: il nastro dei biglietti avvolge il nemico
				{ 1.3, function()
					if not (st.T and S.alive(rec) and u.alive) then
						return
					end
					local T = st.T
					S.show("label", st.L + UP * 8, { tx = "NUOVO RECORD!", c = TICKET[1], size = 0.9 })
					S.show("glitch", parts[2], { c = neon, c2 = TICKET[2] })
					S.warn(T, 4.5, 0.7, TICKET[1])
					local tk = {}
					for j = 1, 12 do
						local ang = j * 0.95
						local rad = 4.4 - j * 0.24
						local p = T + Vector3.new(math.cos(ang), 0, math.sin(ang)) * rad + UP * (0.2 + j * 0.22)
						tk[j] = S.part({ size = Vector3.new(1.1, 0.1, 0.6), color = TICKET[j % 2 + 1], transp = 1, life = 2.4,
							cf = CFrame.new(p) * CFrame.Angles(0, -ang, 0.3) })
					end
					S.anim(0.65, function(a)
						local n = math.floor(a * 12 + 0.5)
						for j = 1, n do
							if tk[j].Parent then
								tk[j].Transparency = 0
							end
						end
					end)
					st.tk = tk
				end },
				{ 2.0, function()
					if not (st.T and S.alive(rec) and u.alive) then
						return
					end
					S.say(st.T + UP * 5, "IMPACCHETTATO!", TICKET[2], 0.7)
					local _, list = S.hit(u, st.T, 4.5, 3 * k, { knock = 0, slow = 1.2, fx = item.fx, bag = rec })
					for i = 1, #(list or {}) do
						S.status(list[i].u, "glue", 0.8, 1, u)
					end
				end },
				-- TILT: traballa e crolla in avanti
				{ 2.1, function()
					if not (st.base and S.alive(rec) and u.alive) then
						return
					end
					st.hitP = st.L - st.d * 3.3 * s
					S.warn(st.hitP, 4.5, 0.75, neon)
					S.say(parts[3], "TILT!", BTN, 0.7)
					S.anim(0.7, function(a)
						put(tilt(st.base, math.sin(a * 30) * 0.08))
					end)
				end },
				{ 2.85, function()
					if not (st.base and S.alive(rec) and u.alive) then
						return
					end
					S.anim(0.25, function(a)
						put(tilt(st.base, (math.pi / 2) * a * a))
					end, function()
						if not u.alive then
							return
						end
						S.fx("quake", { big = true, pos = st.hitP, r = 7 })
						S.show("bolt", st.hitP, { c = neon })
						S.show("label", st.hitP + UP * 6, { tx = "GAME OVER... RIPROVA?", c = neon, size = 0.9 })
						S.hit(u, st.hitP, 4.5, 8 * k, { knock = 22, up = 12, stun = 0.5, fx = item.fx, bag = rec })
					end)
				end },
				{ 3.6, function()
					for i = 1, #parts do
						S.fade(parts[i], 0.5)
					end
					for j = 1, #(st.tk or {}) do
						S.fade(st.tk[j], 0.4)
					end
				end },
			})
		end,
	}
end

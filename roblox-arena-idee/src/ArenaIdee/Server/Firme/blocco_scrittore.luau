-- BLOCCO DELLO SCRITTORE (stella P, strike): il blocco di marmo "niente idee" cade come sempre. In piu'
-- sopra il nemico si gonfia una nuvoletta dei pensieri vuota, con dentro solo tre puntini: "...". Lo
-- scrittore aspetta, "MMMH...", ma niente. E i tre puntini, stufi, cadono giu' uno alla volta e si
-- gonfiano come sassi: "PUNTO.", "PUNTO..", "PUNTO..." (ognuno col suo cerchio). Nella nuvola rimasta
-- vuota si accende una stellina: "IDEA!", e la nuvola scoppia in una pioggia di lettere che lo spinge via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CLOUD = Color3.fromRGB(250, 250, 255)
	local STAR = Color3.fromRGB(255, 215, 60)
	-- i batuffoli della nuvoletta: { dx, dy, raggio } (gli ultimi due sono le bollicine che scendono)
	local PUFF = { { 0, 0, 4 }, { -2.2, -0.3, 3 }, { 2.2, -0.2, 3.2 }, { 0, 1.3, 3 }, { -2.6, -2.8, 1.1 }, { -3.3, -4, 0.7 } }
	local NAMES = { "PUNTO.", "PUNTO..", "PUNTO..." }

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 4.4
			rec.expires = G.now() + 4.4
			if not (u and u.alive and u.root) then
				return
			end
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cW = item.colors[1] or CLOUD
			local cG = item.colors[2] or Color3.fromRGB(150, 150, 160)
			local c = G.fxColor(item.fx, STAR)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local L = 3.9
				local C = P + UP * 10
				local face = CFrame.lookAt(C, C - d)
				local puffs, dots = {}, {}
				for i = 1, #PUFF do
					puffs[i] = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = cW, life = L })
				end
				for i = 1, 3 do
					dots[i] = S.part({ shape = "Ball", size = Vector3.new(0.9, 0.9, 0.9), color = cG, mat = "Slate", life = L })
				end
				local star = S.part({ shape = "Ball", size = Vector3.new(0.2, 0.2, 0.2), color = STAR, neon = true, transp = 1, life = L })
				local st = { s = 0, free = {} }
				S.loop(function(dt, t)
					if not star.Parent then
						return false
					end
					local wob = math.sin(t * 2) * 0.2
					for i = 1, #PUFF do
						local p = PUFF[i]
						local r = p[3] * st.s
						puffs[i].Size = Vector3.new(r, r, r)
						puffs[i].CFrame = face * CFrame.new(p[1], p[2] + wob, 0.3)
					end
					for i = 1, 3 do
						if not st.free[i] then
							dots[i].CFrame = face * CFrame.new((i - 2) * 1.3, wob, -1.6)
						end
					end
					star.CFrame = face * CFrame.new(0, wob, -1.8)
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.s = S.ease.back(a)
				end)
				S.say(C + UP * 3, "MMMH...", cG, 0.7)
				local function drop(i, at)
					G.after(at, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local T = S.ground((e and e.alive) and G.pos(e) or P)
						S.warn(T, 2.6, 0.7, c)
						G.after(0.4, function()
							st.free[i] = true
							local part = dots[i]
							local from = part.Position
							S.anim(0.3, function(a)
								local s = 0.9 + 1.7 * a
								part.Size = Vector3.new(s, s, s)
								part.CFrame = CFrame.new(from:Lerp(T + UP * 1.3, a * a))
							end, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.fx("thud", { pos = T, r = 2.5 })
								S.show("label", T + UP * 5, { tx = NAMES[i], c = cG, size = 0.8 + i * 0.15 })
								S.hit(u, T, 2.6, (i == 3 and 5 or 4) * k, { stun = (i == 3) and 0.5 or 0.25, knock = 4, fx = item.fx, bag = rec })
								S.fade(part, 0.4)
							end)
						end, "blocco cade")
					end, "blocco punto")
				end
				drop(1, 0.4)
				drop(2, 1.1)
				drop(3, 1.8)
				S.seq({
					{ 2.65, function()
						if not S.alive(rec) then
							return
						end
						star.Transparency = 0
						S.anim(0.25, function(a)
							local s = 2.4 * S.ease.back(a)
							star.Size = Vector3.new(s, s, s)
						end)
						S.say(C + UP * 3, "IDEA!", STAR, 0.7)
						S.warn(S.ground(C), 5, 0.6, c)
					end },
					{ 3.25, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.show("glyphs", C, { tx = "ABCDEFGHIJ", c = STAR, mode = "burst", n = 12 })
						S.show("confetti", C, { c = STAR, c2 = cW, n = 18 })
						S.fx("poof", { c = cW, pos = C, r = 5 })
						S.hit(u, S.ground(C), 5, 5 * k, { knock = 22, up = 8, fx = item.fx, bag = rec })
						for i = 1, #PUFF do
							S.fade(puffs[i], 0.25)
						end
						S.fade(star, 0.3)
					end },
				})
			end, "blocco_scrittore")
		end,
	}
end

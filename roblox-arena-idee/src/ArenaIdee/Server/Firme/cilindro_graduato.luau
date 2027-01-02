-- CILINDRO GRADUATO (stella O, throw): il cilindro che fa splash resta. In piu' dal cielo cala un CILINDRO
-- GRADUATO gigante a testa in giu' che chiude dentro il nemico come una campana ("TUNK!"). Sopra un becher
-- volante si inclina e ci versa l'acqua: il livello sale tacca dopo tacca, "25... 50... 75... 100 ml!",
-- e chi e' dentro va piano. Poi "TROPPO PIENO!": il vetro trema e trabocca in un'onda che spazza tutti via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GLASS = Color3.fromRGB(200, 235, 255)
	local WATER = Color3.fromRGB(60, 150, 255)
	local WHITE = Color3.fromRGB(250, 250, 250)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local sz = math.clamp(item.size or 1, 0.8, 1.3)
			local cW = item.colors[1] or WATER
			local cG = item.colors[2] or GLASS
			local c = G.fxColor(item.fx, cW)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local Rg = 3 * sz
				local Hc = 9
				local L = 3.8
				local glass = S.part({ shape = "Cylinder", size = Vector3.new(Hc, Rg * 2, Rg * 2), color = cG, mat = "Glass", transp = 0.65, life = L })
				local rim = S.part({ shape = "Cylinder", size = Vector3.new(0.5, Rg * 2 + 0.6, Rg * 2 + 0.6), color = cG, mat = "Glass", transp = 0.3, life = L })
				local water = S.part({ shape = "Cylinder", size = Vector3.new(0.1, Rg * 2 - 0.3, Rg * 2 - 0.3), color = cW, transp = 0.35, life = L })
				local ticks = {}
				for i = 1, 4 do
					ticks[i] = S.part({ size = Vector3.new(1.2, 0.15, 0.1), color = WHITE, neon = true, life = L })
				end
				local beaker = S.prop("bottle", "beaker", { cG, cW }, 2.5)
				S.remove(beaker, L)
				local stream = S.part({ shape = "Cylinder", size = Vector3.new(1, 0.5, 0.5), color = cW, neon = true, transp = 1, life = L })
				-- y = altezza del cilindro (cala dal cielo), lvl = livello dell'acqua (0..1), jit = tremolio, pour = getto
				local st = { y = 30, lvl = 0, jit = 0, pour = 0, tip = 0 }
				S.loop(function(dt, t)
					if not (glass.Parent and water.Parent) then
						return false
					end
					local j = Vector3.new(math.sin(t * 55), 0, math.cos(t * 43)) * 0.18 * st.jit
					local B = P + UP * st.y + j
					glass.CFrame = CFrame.new(B + UP * (Hc / 2)) * CFrame.Angles(0, 0, math.pi / 2)
					rim.CFrame = CFrame.new(B + UP * 0.25) * CFrame.Angles(0, 0, math.pi / 2)
					local h = math.max(0.1, (Hc - 0.6) * st.lvl)
					water.Size = Vector3.new(h, Rg * 2 - 0.3, Rg * 2 - 0.3)
					water.CFrame = CFrame.new(B + UP * (h / 2 + 0.05)) * CFrame.Angles(0, 0, math.pi / 2)
					for i = 1, 4 do
						local q = B + UP * (Hc * i / 5) - d * (Rg + 0.05)
						if ticks[i].Parent then
							ticks[i].CFrame = CFrame.lookAt(q, q - d)
						end
					end
					local top = B + UP * (Hc + 3.5) + d * 1.5
					if beaker.Parent then
						S.place(beaker, CFrame.lookAt(top, top - d) * CFrame.Angles(-st.tip * 1.9, 0, 0))
					end
					if st.pour > 0 then
						local a = top - d * 1.2
						local b = B + UP * (h + 0.2)
						stream.Transparency = 0.2
						stream.Size = Vector3.new((a - b).Magnitude, 0.5, 0.5)
						stream.CFrame = CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(0, math.pi / 2, 0)
					else
						stream.Transparency = 1
					end
					return S.alive(rec)
				end, L)
				S.warn(P, Rg + 0.5, 0.6, c)
				S.say(P + UP * 9, "ATTENTO ALLA CAMPANA!", cG, 0.6)
				S.anim(0.6, function(a)
					st.y = 30 * (1 - a * a)
				end, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					S.show("label", P + UP * (Hc + 1), { tx = "TUNK!", c = cG, size = 1 })
					S.fx("thud", { pos = P, r = 3 })
					S.hit(u, P, Rg + 0.5, 4 * k, { knock = 2, slow = 1.6, fx = item.fx, bag = rec })
				end)
				local marks = { "25 ml", "50 ml", "75 ml", "100 ml!" }
				S.seq({
					{ 0.7, function()
						if not S.alive(rec) then
							return
						end
						S.anim(0.25, function(a)
							st.tip = a
						end)
						st.pour = 1
						S.show("meter", P + UP * (Hc + 2), { tx = "ml", c = cW, dur = 1.2 })
						S.anim(1.2, function(a)
							st.lvl = a
						end)
						for i = 1, 4 do
							G.after(0.3 * i, function()
								S.show("label", P + UP * (Hc * i / 5) - d * (Rg + 1), { tx = marks[i], c = WHITE, size = 0.6 + i * 0.1 })
							end, "cilindro tacca")
						end
					end },
					{ 1.95, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.pour = 0
						st.tip = 0
						st.jit = 1
						S.say(P + UP * (Hc + 2), "TROPPO PIENO!", cW, 0.8)
						S.warn(P, 6.5 * sz, 0.7, c)
					end },
					{ 2.65, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						st.jit = 0
						S.show("label", P + UP * 6, { tx = "SPLAAASH!", c = cW, size = 1.4 })
						S.fx("geyser", { c = cW, pos = P, r = 4 })
						S.show("ring", P + UP * 0.5, { c = cW, r = 6.5 * sz, n = 2, dur = 0.5 })
						S.show("props", P + UP * 2, { c = cW, n = 8, mode = "ball" })
						S.hit(u, P, 6.5 * sz, 9 * k, { knock = 26, up = 10, fx = item.fx, bag = rec })
						st.lvl = 0
						S.fade(glass, 0.4)
						S.fade(rim, 0.4)
						S.remove(water, 0.45)
						for i = 1, 4 do
							S.remove(ticks[i])
						end
						if beaker.Parent then
							S.remove(beaker, 0.1)
						end
					end },
				})
			end, "cilindro_graduato")
		end,
	}
end

-- BURIAN (stella P, strike): il muro di gelo siberiano avanza come sempre. In piu' dietro al nemico sale da
-- terra una FINESTRA gigante di legno: le ante si spalancano da sole, "SBAM!", e dentro c'e' tutto il freddo
-- della steppa. Le tendine svolazzano, una riga di brina corre per terra (l'avviso) e lo SPIFFERO gelato lo
-- investe in una raffica di fiocchi: "BRRR... CHE CORRENTE!". Poi una voce dall'alto, "CHIUDI QUELLA
-- FINESTRA!": le ante sbattono e tutta la finestra crolla in avanti di piatto (striscia d'avviso): "SBADAM!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local WOOD = Color3.fromRGB(235, 235, 225)
	local ICE = Color3.fromRGB(170, 225, 255)
	local CURTAIN = Color3.fromRGB(255, 240, 200)
	local W, HH = 8, 8

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4
			rec.expires = G.now() + 4
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cF = item.colors[1] or WOOD
			local cI = item.colors[2] or ICE
			local c = G.fxColor(item.fx, cI)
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
				local Wp = P + d * 5.5
				local f = -d
				local L = 3.6
				local bars = {}
				local bs = { Vector3.new(W + 0.8, 0.8, 0.8), Vector3.new(W + 0.8, 0.8, 0.8), Vector3.new(0.8, HH, 0.8), Vector3.new(0.8, HH, 0.8) }
				for i = 1, 4 do
					bars[i] = S.part({ size = bs[i], color = cF, mat = "Wood", life = L })
				end
				local pane = S.part({ size = Vector3.new(W, HH, 0.2), color = Color3.fromRGB(40, 70, 130), neon = true, transp = 0.35, life = L })
				local sh = {}
				for i = 1, 2 do
					sh[i] = S.part({ size = Vector3.new(W / 2, HH, 0.4), color = Color3.fromRGB(80, 140, 90), mat = "Wood", life = L })
				end
				local cur = {}
				for i = 1, 2 do
					cur[i] = S.part({ size = Vector3.new(1.4, HH - 1, 0.15), color = CURTAIN, mat = "Fabric", life = L })
				end
				-- rise = uscita da terra, open = ante (0 chiuse, 1 spalancate), fall = crollo in avanti, flap = tende
				local st = { rise = 0, open = 0, fall = 0, flap = 0 }
				S.loop(function(dt, t)
					if not pane.Parent then
						return false
					end
					local hinge = CFrame.lookAt(Wp, Wp + f) * CFrame.new(0, -HH + (HH + 0.5) * st.rise, 0) * CFrame.Angles(-st.fall * math.pi / 2, 0, 0)
					local mid = hinge * CFrame.new(0, HH / 2, 0)
					bars[1].CFrame = hinge * CFrame.new(0, 0, 0)
					bars[2].CFrame = hinge * CFrame.new(0, HH, 0)
					bars[3].CFrame = mid * CFrame.new(-W / 2, 0, 0)
					bars[4].CFrame = mid * CFrame.new(W / 2, 0, 0)
					pane.CFrame = mid * CFrame.new(0, 0, 0.2)
					local ang = st.open * math.rad(105)
					sh[1].CFrame = mid * CFrame.new(-W / 2, 0, -0.3) * CFrame.Angles(0, ang, 0) * CFrame.new(W / 4, 0, 0)
					sh[2].CFrame = mid * CFrame.new(W / 2, 0, -0.3) * CFrame.Angles(0, -ang, 0) * CFrame.new(-W / 4, 0, 0)
					for i = 1, 2 do
						local sx = (i == 1) and -1 or 1
						local wave = math.sin(t * 13 + i) * st.flap
						cur[i].CFrame = mid * CFrame.new(sx * (W / 2 - 1), 0, -0.6 - st.flap * 1.5) * CFrame.Angles(0.5 * st.flap + wave * 0.3, 0, 0)
					end
					return S.alive(rec)
				end, L)
				S.anim(0.35, function(a)
					st.rise = S.ease.back(a)
				end)
				S.seq({
					{ 0.45, function()
						S.anim(0.15, function(a)
							st.open = a
						end)
						S.show("label", Wp + UP * (HH + 2), { tx = "SBAM!", c = cF, size = 1 })
						local a0 = Wp + UP * 0.08
						local mid = a0 + f * 6
						S.part({ size = Vector3.new(5, 0.1, 12), cf = CFrame.lookAt(mid, mid + f), color = c, neon = true, transp = 0.55, life = 0.9 })
						S.warn(P, 4, 0.8, c)
						st.flap = 1
					end },
					{ 1.2, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.say(P + UP * 7, "BRRR... CHE CORRENTE!", c, 0.8)
						S.show("glyphs", P + UP * 3, { tx = "*", c = Color3.fromRGB(255, 255, 255), mode = "burst", n = 10 })
						S.fx("cone", { c = c, dir = f, from = Wp + UP * 3, range = 12 })
						S.line(u, Wp + UP, Wp + f * 12 + UP, 5, 7 * k, { knock = 8, slow = 2, fx = item.fx, bag = rec })
					end },
					{ 1.6, function()
						if not S.alive(rec) then
							return
						end
						st.flap = 0.3
						S.say(Wp + UP * (HH + 3), "CHIUDI QUELLA FINESTRA!", cF, 0.8)
						S.anim(0.12, function(a)
							st.open = 1 - a
						end)
						local mid = Wp + f * (HH / 2) + UP * 0.08
						S.part({ size = Vector3.new(W, 0.1, HH), cf = CFrame.lookAt(mid, mid + f), color = c, neon = true, transp = 0.5, life = 0.8 })
						S.warn(P, 3.5, 0.75, c)
					end },
					{ 2.05, function()
						S.anim(0.3, function(a)
							st.fall = a * a
						end, function()
							if not (S.alive(rec) and u.alive) then
								return
							end
							S.show("label", Wp + f * 4 + UP * 4, { tx = "SBADAM!", c = c, size = 1.4 })
							S.shake(Wp + f * 4, 0.8)
							S.show("smoke", Wp + f * 4, { c = Color3.fromRGB(240, 250, 255), n = 6 })
							S.line(u, Wp, Wp + f * HH, W, 8 * k, { knock = 6, stun = 0.6, fx = item.fx, bag = rec })
						end)
					end },
					{ 3.0, function()
						for i = 1, 4 do
							S.fade(bars[i], 0.4)
						end
						S.fade(pane, 0.4)
						S.fade(sh[1], 0.4)
						S.fade(sh[2], 0.4)
						S.fade(cur[1], 0.4)
						S.fade(cur[2], 0.4)
					end },
				})
			end, "burian")
		end,
	}
end

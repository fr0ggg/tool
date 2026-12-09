-- BLOCCO DI CEMENTO (stella Q, throw): il blocco pesante coi buchi che vola sul nemico resta. In piu' tra te
-- e il nemico cade un blocco TESTARDO: "NON MI SPOSTO!". Una spinta, "SPINGI!"... niente. "UFF!"... niente.
-- Poi sbuffa "VA BENE, VA BENE..." e si sposta da solo, ma a modo suo: si ribalta di testa una volta,
-- "TONK!", e poi un'altra, finendo addosso al nemico (il cerchio e' l'avviso): "PATAPUM!". "VISTO? MI SONO SPOSTATO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(150, 150, 145)
	local DARK = Color3.fromRGB(45, 45, 48)
	local ORANGE = Color3.fromRGB(255, 150, 40)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.9
			rec.expires = G.now() + 3.9
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			pcall(S.base, u, item, { pos = spot }, rec.ps)
			G.after(0.3, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cB = item.colors[1] or GREY
				local c = G.fxColor(item.fx, ORANGE)
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				local C0 = P - d * 4.1 + UP * 0.65
				local L = 3.4
				local blk = S.part({ size = Vector3.new(1.4, 1.3, 2.8), color = cB, mat = "Concrete", life = L })
				local h1 = S.part({ size = Vector3.new(0.8, 0.06, 0.8), color = DARK, life = L })
				local h2 = S.part({ size = Vector3.new(0.8, 0.06, 0.8), color = DARK, life = L })
				local st = { wob = 0 }
				local rest = CFrame.lookAt(C0, C0 + d)
				blk.CFrame = rest + UP * 8
				S.loop(function(dt, t)
					if not blk.Parent then
						return false
					end
					if st.wob > 0 then
						blk.CFrame = rest * CFrame.Angles(0, math.sin(t * 45) * st.wob, 0)
					end
					h1.CFrame = blk.CFrame * CFrame.new(0, 0.66, 0.65)
					h2.CFrame = blk.CFrame * CFrame.new(0, 0.66, -0.65)
					return true
				end, L)
				S.anim(0.25, function(a)
					blk.CFrame = rest + UP * (8 * (1 - a * a))
				end, function()
					S.fx("thud", { pos = C0, r = 2 })
					S.say(blk, "NON MI SPOSTO!", cB, 0.7)
				end)
				-- un passo di capriola: ruota di 90 gradi sullo spigolo davanti in basso
				local function tumble(D, H, t, done)
					local cur = blk.CFrame
					local pivot = cur.Position + d * (D / 2) - UP * (H / 2)
					local F = CFrame.lookAt(pivot, pivot + d)
					local rel = F:Inverse() * cur
					S.anim(t, function(a)
						if blk.Parent then
							blk.CFrame = F * CFrame.Angles(-math.pi / 2 * S.ease.inOut(a), 0, 0) * rel
						end
					end, done)
				end
				S.seq({
					{ 0.55, function()
						S.show("label", C0 - d * 2 + UP * 3, { tx = "SPINGI!", c = c, size = 0.8 })
						st.wob = 0.06
					end },
					{ 0.8, function()
						st.wob = 0
						blk.CFrame = rest
					end },
					{ 0.95, function()
						S.show("label", C0 - d * 2 + UP * 3.5, { tx = "UFF!", c = c, size = 0.9 })
						st.wob = 0.08
					end },
					{ 1.2, function()
						st.wob = 0
						blk.CFrame = rest
						S.say(blk, "VA BENE, VA BENE...", cB, 0.6)
						S.warn(P, 3.4, 1.0, c)
					end },
					{ 1.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						tumble(2.8, 1.3, 0.3, function()
							S.show("label", C0 + d * 2 + UP * 4, { tx = "TONK!", c = cB, size = 0.8 })
							S.fx("thud", { pos = C0 + d * 2, r = 2 })
							tumble(1.3, 2.8, 0.35, function()
								if not (S.alive(rec) and u.alive) then
									return
								end
								S.show("label", P + UP * 5.5, { tx = "PATAPUM!", c = c, size = 1.2 })
								S.show("props", P + UP, { mode = "cube", c = cB, n = 8, size = 0.4 })
								S.shake(P, 0.35)
								S.hit(u, P, 3.4, 10 * k, { knock = 20, up = 7, stun = 0.5, fx = item.fx, bag = rec })
							end)
						end)
					end },
					{ 2.6, function()
						S.say(blk, "VISTO? MI SONO SPOSTATO!", cB, 0.8)
					end },
					{ 3.0, function()
						S.fade(blk, 0.35)
						S.fade(h1, 0.35)
						S.fade(h2, 0.35)
					end },
				})
			end, "blocco_cemento")
		end,
	}
end

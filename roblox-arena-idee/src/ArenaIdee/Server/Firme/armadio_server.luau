-- ARMADIO DEI SERVER (stella O, build): il fortino che ronza si monta come sempre. In piu' davanti al nemico
-- spunta un secondo ARMADIO DEI SERVER, girato verso di lui: lo sportello si apre, "DATI IN USCITA!", e i
-- quattro cassetti dei server schizzano fuori uno alla volta come pistoni sulle loro guide, "PUSH!",
-- "PUSH!", "PUSH!" (il cerchio e' l'avviso). Per finire escono tutti e quattro insieme: "UPLOAD COMPLETO!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLACK = Color3.fromRGB(30, 32, 38)
	local STEEL = Color3.fromRGB(150, 155, 165)
	local BLUE = Color3.fromRGB(60, 160, 255)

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
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cB = item.colors[1] or BLACK
			local cN = item.colors[2] or BLUE
			local c = G.fxColor(item.fx, cN)
			G.after(0.2, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 55)
				local P = S.ground(e and G.pos(e) or (S.ground(G.pos(u)) + dir * 14))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local R = S.ground(P - d * 7.5)
				local L = 3.8
				local rack = S.prop("tech", "server_rack", { cB, cN }, 5)
				local F = S.face(R, d)
				S.place(rack, F * CFrame.new(0, -5, 0))
				S.remove(rack, L)
				local door = S.lid(rack, { size = Vector3.new(2.8, 4.4, 0.2), pos = Vector3.new(0, 2.4, -1.6), hinge = Vector3.new(-1.4, 0, 0), axis = "y", color = cB, mat = "Metal" })
				local drawers = {}
				local leds = {}
				local ext = {}
				for i = 1, 4 do
					drawers[i] = S.part({ size = Vector3.new(2.6, 0.75, 1), color = STEEL, mat = "Metal", life = L })
					leds[i] = S.part({ size = Vector3.new(2.6, 0.2, 0.15), color = cN, neon = true, life = L })
					ext[i] = 0
				end
				local st = { sink = 5 }
				S.loop(function(dt, t)
					if not rack.Parent then
						return false
					end
					S.place(rack, F * CFrame.new(0, -st.sink, 0))
					for i = 1, 4 do
						local len = 1 + ext[i]
						local D = F * CFrame.new(0, 0.9 + (i - 1) * 0.95 - st.sink, -1.5 - len / 2)
						drawers[i].Size = Vector3.new(2.6, 0.75, len)
						drawers[i].CFrame = D
						leds[i].CFrame = D * CFrame.new(0, 0.2, -len / 2 - 0.05)
						leds[i].Transparency = ((math.floor(t * 8) + i) % 3 == 0) and 0.7 or 0
					end
					return S.alive(rec)
				end, L)
				S.anim(0.3, function(a)
					st.sink = 5 * (1 - S.ease.back(a))
				end)
				S.seq({ { 0.35, function()
					door:open(0.3, -115)
					S.say(R + UP * 7, "DATI IN USCITA!", cN, 0.8)
				end } })
				S.warn(P, 3.2, 1.9, c)
				local function punch(i, final)
					local full = 6.5
					S.anim(0.08, function(a)
						ext[i] = full * a
					end, function()
						S.anim(0.3, function(a)
							ext[i] = full * (1 - a)
						end)
					end)
					if final then
						return
					end
					S.show("label", P + UP * (5 + i * 0.5), { tx = "PUSH!", c = cN, size = 0.8 })
					if S.alive(rec) and u.alive then
						S.hit(u, P, 3.2, 4 * k, { knock = 5, fx = item.fx, bag = rec })
					end
				end
				for i = 1, 3 do
					G.after(0.85 + (i - 1) * 0.4, function()
						if S.alive(rec) and rack.Parent then
							punch(i, false)
						end
					end, "armadio_server cassetto")
				end
				S.seq({
					{ 1.95, function()
						S.say(R + UP * 7, "BZZZ... BACKUP!", cN, 0.6)
						S.warn(P, 4, 0.6, c)
					end },
					{ 2.55, function()
						if not (S.alive(rec) and u.alive and rack.Parent) then
							return
						end
						for i = 1, 4 do
							punch(i, true)
						end
						S.show("label", P + UP * 7, { tx = "UPLOAD COMPLETO!", c = c, size = 1.2 })
						S.show("glyphs", P + UP * 3, { tx = "01", c = c, n = 12, mode = "burst" })
						S.shake(P, 0.5)
						S.hit(u, P, 4, 10 * k, { knock = 28, up = 8, stun = 0.5, fx = item.fx, bag = rec })
					end },
					{ 3.1, function()
						door:close(0.25)
						S.anim(0.5, function(a)
							st.sink = 5 * a
						end)
					end },
				})
			end, "armadio_server")
		end,
	}
end

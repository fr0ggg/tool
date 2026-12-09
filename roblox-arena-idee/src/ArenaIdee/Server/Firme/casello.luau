-- CASELLO (stella K, trappola): chi passa resta bloccato e sputa monete, come sempre. In piu' accanto al
-- nemico spunta un CASELLO in miniatura con la sbarra a strisce alzata: "ALT! PEDAGGIO!". La sbarra si
-- abbassa sulla sua testa (il cerchio e' l'avviso), "DONG!", lo tiene fermo e gli scuote fuori le monete,
-- "DLIN DLIN DLIN"; poi "BUON VIAGGIO!": si rialza di scatto e lo spazza via.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local YEL = Color3.fromRGB(255, 205, 40)
	local WHITE = Color3.fromRGB(250, 250, 250)
	local GLASS = Color3.fromRGB(120, 190, 230)
	local GOLD = Color3.fromRGB(255, 200, 60)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.5
			rec.expires = G.now() + 4.5
			local u = S.owner(rec)
			if not (u and u.alive) then
				return
			end
			local item = rec.item
			S.base(u, item, { pos = spot }, rec.ps)
			local k = S.mul(item)
			local cA = item.colors[1] or YEL
			local cB = item.colors[2] or WHITE
			local c = G.fxColor(item.fx, GOLD)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 50)
				local P = S.ground(e and G.pos(e) or spot)
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = S.dir(u)
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				local B = P + side * 4.5
				local L = 3.6
				local booth = S.part({ size = Vector3.new(2.6, 4, 2.6), color = cB, life = L, cf = S.face(B + UP * 2, -side) })
				local roof = S.part({ size = Vector3.new(3.4, 0.5, 3.4), color = cA, life = L, cf = S.face(B + UP * 4.25, -side) })
				local win = S.part({ size = Vector3.new(1.8, 1.4, 0.2), color = GLASS, mat = "Glass", life = L, cf = S.face(B + UP * 2.6 - side * 1.3, -side) })
				local arm = {}
				for j = 1, 3 do
					arm[j] = S.part({ size = Vector3.new(0.5, 0.5, 2), color = (j % 2 == 1) and cA or cB, life = L })
				end
				-- st.a = angolo della sbarra (1.45 = alzata, 0 = abbassata), st.j = scossone
				local st = { a = 1.45, j = 0 }
				local H = P + side * 3 + UP * 3.4
				S.loop(function(dt, t)
					if not booth.Parent then
						return false
					end
					local a = st.a + math.sin(t * 40) * st.j
					local ad = -side * math.cos(a) + UP * math.sin(a)
					for j = 1, 3 do
						local p = H + ad * (1 + 2 * (j - 1))
						arm[j].CFrame = CFrame.lookAt(p, p + ad)
					end
					return S.alive(rec)
				end, L)
				S.say(booth, "ALT! PEDAGGIO!", cA, 0.9)
				S.warn(P, 3, 0.8, c)
				S.seq({
					{ 0.8, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.12, function(a)
							st.a = 1.45 * (1 - a * a)
						end)
						S.show("label", P + UP * 6, { tx = "DONG!", c = cA, size = 1.2 })
						S.hit(u, P, 3, 6 * k, { knock = 0, stun = 1.4, fx = item.fx, bag = rec })
					end },
					{ 1, function()
						st.j = 0.06
						for i = 0, 2 do
							G.after(i * 0.3, function()
								S.fx("coins", { pos = P + UP * 2 })
								S.show("label", P + UP * (4 + i), { tx = "DLIN", c = GOLD, size = 0.6 })
							end, "casello monete")
						end
					end },
					{ 1.9, function()
						st.j = 0
						S.warn(P, 3.5, 0.6, c)
					end },
					{ 2.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.15, function(a)
							st.a = 1.45 * S.ease.back(a)
						end)
						S.say(booth, "BUON VIAGGIO!", cA, 0.9)
						S.fx("pulse", { pos = P + UP * 2, r = 3.5, c = cA })
						S.hit(u, P, 3.5, 6 * k, { knock = 34, up = 14, fx = item.fx, bag = rec })
					end },
					{ 3.1, function()
						S.fade(booth, 0.4)
						S.fade(roof, 0.4)
						S.fade(win, 0.4)
						for j = 1, 3 do
							S.fade(arm[j], 0.4)
						end
					end },
				})
			end, "casello")
		end,
	}
end

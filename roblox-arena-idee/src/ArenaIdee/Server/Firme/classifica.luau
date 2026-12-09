-- CLASSIFICA (stella K, costruzione): la classifica che spara stelline resta. In piu' dietro al nemico sale
-- un TABELLONE coi tre posti oro, argento e bronzo, e lui entra in classifica... dal basso: sopra la sua
-- testa compaiono le frecce rosse del sorpasso, "GIU' DI UNO!" e "GIU' DI DIECI!", che gli cadono
-- addosso una dopo l'altra (ognuna col suo cerchio). Alla fine da terra schizza una grande freccia d'oro
-- all'insu' che lo spara in cielo tra i fuochi: "FUORI CLASSIFICA!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GOLD = Color3.fromRGB(255, 200, 50)
	local SILVER = Color3.fromRGB(200, 205, 215)
	local BRONZE = Color3.fromRGB(205, 125, 60)
	local RED = Color3.fromRGB(235, 50, 50)
	local PANEL = Color3.fromRGB(30, 35, 60)

	-- freccia triangolare: due cunei schiena contro schiena + l'asta; down = punta in giu'
	local function arrow(col, size, life)
		local a = { size = size }
		a.l = S.part({ shape = "Wedge", size = Vector3.new(0.6, size, size), color = col, neon = true, life = life })
		a.r = S.part({ shape = "Wedge", size = Vector3.new(0.6, size, size), color = col, neon = true, life = life })
		a.s = S.part({ size = Vector3.new(0.6, size * 1.1, size * 0.8), color = col, neon = true, life = life })
		return a
	end
	local function putArrow(a, pos, d, down)
		local cf = CFrame.fromMatrix(pos, d, down and -UP or UP)
		local z = a.size / 2
		if a.l.Parent then
			a.l.CFrame = cf * CFrame.new(0, 0, -z)
			a.r.CFrame = cf * CFrame.new(0, 0, z) * CFrame.Angles(0, math.pi, 0)
			a.s.CFrame = cf * CFrame.new(0, -a.size * 1.05, 0)
		end
	end
	local function dropArrow(a)
		S.fade(a.l, 0.3)
		S.fade(a.r, 0.3)
		S.fade(a.s, 0.3)
	end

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
			local cG = G.fxColor(item.fx, item.colors[1] or GOLD)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (spot + dir * 12))
				local d = G.flatDir(G.pos(u), P)
				if d.Magnitude < 0.1 then
					d = dir
				end
				local side = Vector3.new(-d.Z, 0, d.X)
				-- il tabellone: due pali, il pannello blu e le tre righe del podio
				local Bd = S.ground(P + d * 7)
				local parts = {
					S.part({ size = Vector3.new(0.5, 9, 0.5), color = SILVER, mat = "Metal", life = 3.9 }),
					S.part({ size = Vector3.new(0.5, 9, 0.5), color = SILVER, mat = "Metal", life = 3.9 }),
					S.part({ size = Vector3.new(8, 5, 0.4), color = PANEL, life = 3.9 }),
					S.part({ size = Vector3.new(6.8, 1, 0.2), color = GOLD, neon = true, life = 3.9 }),
					S.part({ size = Vector3.new(5.8, 1, 0.2), color = SILVER, neon = true, life = 3.9 }),
					S.part({ size = Vector3.new(4.8, 1, 0.2), color = BRONZE, neon = true, life = 3.9 }),
				}
				local offs = { CFrame.new(-3.7, 4.5, 0), CFrame.new(3.7, 4.5, 0), CFrame.new(0, 6.5, 0), CFrame.new(0, 7.8, -0.3), CFrame.new(-0.5, 6.5, -0.3), CFrame.new(-1, 5.2, -0.3) }
				S.anim(0.4, function(a)
					local base = S.face(Bd - UP * 9 * (1 - S.ease.back(a)), -d)
					for i = 1, #parts do
						if parts[i].Parent then
							parts[i].CFrame = base * offs[i]
						end
					end
				end, function()
					S.say(parts[3], "CLASSIFICA", cG, 2.6)
				end)
				S.fx("uproot", { pos = Bd, r = 4 })
				-- due frecce rosse dall'alto, poi quella d'oro da terra
				local plan = {
					{ t = 0.35, size = 1.6, dmg = 5, tx = "GIU' DI UNO!", lab = "-1" },
					{ t = 1.05, size = 2.3, dmg = 6, tx = "GIU' DI DIECI!", lab = "-10" },
				}
				for i = 1, #plan do
					local pl = plan[i]
					S.seq({ { pl.t, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = S.ground(e and e.alive and G.pos(e) or P)
						local ar = arrow(RED, pl.size, 2)
						local top = Q + UP * 15
						putArrow(ar, top, d, true)
						S.say(top, pl.tx, RED, 0.8)
						S.warn(Q, 3.5, 0.75, RED)
						S.seq({ { 0.45, function()
							S.anim(0.3, function(a)
								putArrow(ar, top:Lerp(Q + UP * (pl.size * 1.6), a * a), d, true)
							end, function()
								if not (S.alive(rec) and u.alive) then
									dropArrow(ar)
									return
								end
								S.show("label", Q + UP * 6, { tx = pl.lab, c = RED, size = 1.1 })
								S.hit(u, Q, 3.5, pl.dmg * k, { knock = 8, stun = 0.3, fx = item.fx, bag = rec })
								S.shake(Q, 0.5)
								dropArrow(ar)
							end)
						end } })
					end } })
				end
				S.seq({
					{ 1.85, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						local Q = S.ground(e and e.alive and G.pos(e) or P)
						S.warn(Q, 4, 0.65, cG)
						local ar = arrow(cG, 2.6, 1.6)
						putArrow(ar, Q - UP * 3, d, false)
						S.seq({ { 0.65, function()
							if not (S.alive(rec) and u.alive) then
								dropArrow(ar)
								return
							end
							S.show("label", Q + UP * 8, { tx = "FUORI CLASSIFICA!", c = cG, size = 1.3 })
							S.hit(u, Q, 4, 7 * k, { knock = 10, up = 48, fx = item.fx, bag = rec })
							S.anim(0.45, function(a)
								putArrow(ar, Q - UP * 3 + UP * 16 * S.ease.out(a), d, false)
							end, function()
								S.show("firework", Q + UP * 14, { c = cG, c2 = SILVER, n = 10 })
								dropArrow(ar)
							end)
						end } })
					end },
					{ 3.3, function()
						for i = 1, #parts do
							S.fade(parts[i], 0.4)
						end
					end },
				})
			end, "classifica")
		end,
	}
end

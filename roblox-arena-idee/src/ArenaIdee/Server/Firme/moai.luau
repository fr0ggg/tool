-- MOAI (stella D): la grande testa di pietra sale lenta dal terreno davanti a te, fra polvere e sassolini,
-- e fissa i nemici in silenzio solenne (fumetto "..."): chi incrocia il suo sguardo rallenta, intimidito.
-- Poi la statua si inclina in avanti (a terra si accende la fila dove cadra': l'avviso) e si abbatte di
-- faccia, "TUMP!", con un'onda di polvere. Si rialza piano, sempre serissima, e torna sotto terra.
-- (Un monumento rispettato: e' solo una statua che "cade e si rialza", niente prese in giro.)
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STONE = Color3.fromRGB(120, 115, 105)
	local DUST = Color3.fromRGB(190, 175, 150)

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			local u = S.owner(rec)
			local item = rec.item
			rec.life = 5
			rec.expires = G.now() + 5
			if not (u and u.alive) then
				return
			end
			local k = S.mul(item)
			local c = G.fxColor(item.fx, DUST)
			local H = 9 * math.clamp(item.size or 1, 0.9, 1.6)
			local statue = S.model(item, { height = H })
			rec.statue = statue
			S.remove(statue, 5)
			local base = S.ground(spot)
			local face = dir
			local tilt = 0
			local sink = H
			local function put()
				if statue.Parent then
					S.place(statue, S.face(base - UP * sink, face) * CFrame.new(0, 0, -H * 0.15) * CFrame.Angles(-tilt, 0, 0) * CFrame.new(0, 0, H * 0.15))
				end
			end
			put()
			-- 1) sale dal terreno
			S.fx("uproot", { pos = base, r = 3 })
			S.show("props", base, { c = STONE, n = 8, mode = "cube", size = 0.5 })
			S.anim(0.7, function(a)
				sink = H * (1 - S.ease.out(a))
				put()
			end)
			S.seq({
				-- 2) lo sguardo: si gira verso il nemico e lo fissa
				{ 0.75, function()
					if not (S.alive(rec) and u.alive) then
						return
					end
					local e = S.enemy(u, 45)
					if e then
						face = G.flatDir(base, G.pos(e))
						put()
					end
					S.say(statue, "...", Color3.new(1, 1, 1), 1.2)
					local list = S.targets(u.team, base + face * 10, 12)
					for i = 1, #list do
						S.status(list[i].u, "slow", 1.4, 0.5, u)
						S.show("label", G.pos(list[i].u) + UP * 3, { tx = "!", c = Color3.new(1, 1, 1), size = 0.7 })
					end
					-- la fila dove cadra' (resta ferma: l'avviso)
					for i = 1, 3 do
						S.warn(base + face * (H * i / 3), 3.2, 1.35, c)
					end
				end },
				-- 3) si inclina e cade di faccia
				{ 1.3, function()
					if not statue.Parent then
						return
					end
					S.anim(0.45, function(a)
						tilt = math.rad(15) * a
						put()
					end)
				end },
				{ 1.75, function()
					if not (S.alive(rec) and u.alive and statue.Parent) then
						return
					end
					S.anim(0.3, function(a)
						tilt = math.rad(15) + math.rad(73) * a * a
						put()
					end, function()
						local tip = base + face * H
						S.show("label", base + face * (H * 0.6) + UP * 4, { tx = "TUMP!", c = Color3.new(1, 1, 1), size = 1.4 })
						S.shake(base + face * (H * 0.5), 2)
						S.fx("quake", { pos = base + face * (H * 0.5), r = H * 0.6 })
						S.show("smoke", tip, { c = DUST, n = 8 })
						S.line(u, base, tip, 3, 14 * k, { knock = 45, stun = 0.6, fx = item.fx, bag = rec })
					end)
				end },
				-- 4) si rialza piano e torna sotto terra
				{ 2.6, function()
					if not statue.Parent then
						return
					end
					S.anim(0.8, function(a)
						tilt = math.rad(88) * (1 - S.ease.inOut(a))
						put()
					end, function()
						S.anim(0.9, function(a)
							sink = H * a * a
							put()
						end)
					end)
				end },
			})
		end,
		onEnd = function(rec)
			if rec.statue and rec.statue.Parent then
				S.fade(rec.statue, 0.3)
			end
		end,
	}
end

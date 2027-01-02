-- TELECOMANDO (stella D): un telecomando grande fluttua sopra la tua spalla e punta il nemico con un
-- raggio rosso. Preme tre tasti, ognuno annunciato prima (scritta + cerchio): "|| PAUSA" (il nemico resta
-- congelato in grigio), ">> AVANTI VELOCE" (scatta avanti e indietro a strattoni), "CANALE +1" (sfarfalla
-- come una TV senza segnale e viene spedito dall'altra parte). Poi "CLIC": il telecomando si spegne.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(255, 60, 60)
	local GREY = Color3.fromRGB(175, 175, 185)
	local CYAN = Color3.fromRGB(90, 220, 255)

	local function zap(rec)
		local u = S.owner(rec)
		if not (u and u.alive) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[2] or RED)
		local remote = S.model(item, { height = 2.2 })
		local target = nil
		local function tip()
			return G.pos(u) + UP * 4 + S.dir(u, rec.ps.aim) * 1.5
		end
		-- il telecomando segue la spalla e guarda il bersaglio
		S.loop(function()
			if not (remote.Parent and u.alive and S.alive(rec)) then
				S.remove(remote)
				return false
			end
			local p = tip()
			local look = target and target.alive and G.pos(target) or (p + S.dir(u, rec.ps.aim) * 10)
			S.place(remote, CFrame.lookAt(p, look) * CFrame.Angles(-math.pi / 2, 0, 0))
			return true
		end, 6)
		S.say(remote, "CLIC!", c, 0.6)

		-- un tasto: scritta sopra il nemico, raggio, cerchio (avviso), poi l'effetto su chi e' ancora li'
		local function button(label, col, warnT, fn)
			if not (target and target.alive and u.alive and S.alive(rec)) then
				return
			end
			local at = S.ground(G.pos(target))
			S.show("label", at + UP * 5, { tx = label, c = col })
			S.fx("line", { from = tip(), to = G.pos(target), c = c, w = 0.15 })
			S.warn(at, 4.5, warnT, col)
			G.after(warnT, function()
				if not (u.alive and S.alive(rec)) then
					return
				end
				S.fx("beamhit", { pos = at + UP * 2, c = col })
				local n, list = S.hit(u, at, 4.5, 0, { knock = 0, bag = rec })
				for i = 1, #list do
					fn(list[i].u, at)
				end
			end, "tasto")
		end

		S.seq({
			{ 0.25, function()
				target = G.nearestEnemy(u.team, S.aim(u, rec.ps.aim, 60), 25) or S.enemy(u, 45)
				if not target then
					S.fade(remote, 0.3)
				end
			end },
			-- 1) PAUSA: congelato e grigio
			{ 0.35, function()
				button("|| PAUSA", GREY, 0.6, function(o)
					S.hitOne(u, o, 5 * k, { knock = 0, freeze = 1.2, fx = item.fx, bag = rec })
					S.show("tint", o, { c = GREY, dur = 1.2 })
				end)
			end },
			-- 2) AVANTI VELOCE: strattoni avanti e indietro
			{ 2.0, function()
				button(">> AVANTI VELOCE", CYAN, 0.6, function(o)
					local side = Vector3.new(-S.dir(u).Z, 0, S.dir(u).X)
					S.show("glyphs", o, { tx = ">>", c = CYAN, mode = "burst", n = 6 })
					for i = 0, 3 do
						G.after(i * 0.15, function()
							if o.alive then
								G.knock(o, side * ((i % 2 == 0) and 45 or -45))
								S.hitOne(u, o, 2 * k, { knock = 0, bag = rec })
							end
						end, "avanti veloce")
					end
				end)
			end },
			-- 3) CANALE +1: sfarfalla e finisce dall'altra parte
			{ 3.6, function()
				if target and target.alive then
					S.show("glitch", target, { c = CYAN, dur = 0.9 })
				end
				button("CANALE +1", c, 0.7, function(o, at)
					S.hitOne(u, o, 7 * k, { knock = 0, bag = rec })
					S.show("flash", at, { c = Color3.new(1, 1, 1), r = 8 })
					local d = G.pos(u) - G.pos(o)
					G.knock(o, Vector3.new(d.X, 0, d.Z) * 2.2 + UP * 35)
					S.say(at + UP * 3, "CANALE 2", CYAN, 1)
				end)
			end },
			-- 4) si spegne
			{ 5.0, function()
				if remote.Parent then
					S.say(remote, "CLIC... OFF", GREY, 0.7)
					S.fade(remote, 0.5)
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 6
			rec.expires = G.now() + 6
			zap(rec)
		end,
	}
end

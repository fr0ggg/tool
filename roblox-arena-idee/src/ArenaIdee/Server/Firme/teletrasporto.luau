-- TELETRASPORTO (stella C): "BZZZT..." anelli azzurri ti scendono lungo il corpo e ti smaterializzi;
-- alle spalle del nemico piu' vicino si accende il cerchio d'arrivo. Riappari li' dietro con un lampo
-- ("CUCU'!") e la scossa d'arrivo lo stordisce. Dove eri prima resta la tua sagoma a quadretti che
-- sfarfalla col conto alla rovescia: poi implode risucchiando chi c'e' vicino ed esplode.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local CYAN = Color3.fromRGB(90, 230, 255)
	local WHITE = Color3.fromRGB(235, 250, 255)

	local function run(rec, dir)
		local u = S.owner(rec)
		if not (u and u.alive and u.root) then
			return
		end
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or CYAN)
		local start = G.pos(u)
		local e, dest
		-- il bersaglio si sceglie dopo 0,3 s (il cerchio d'arrivo resta acceso 0,6 s prima del salto)
		local function pick()
			start = G.pos(u)
			e = S.enemy(u, (item.p and item.p.dist) or 45)
			if e then
				dest = S.ground(G.pos(e) + G.flatDir(start, G.pos(e)) * 4)
			else
				dest = S.ground(start + dir * 30)
			end
			S.warn(dest, 4, 0.6, c)
		end

		-- 1) smaterializzazione: anelli che scendono + cerchio d'arrivo
		S.say(u.model, "BZZZT...", c, 0.8)
		S.show("glitch", u, { c = c, dur = 0.9 })
		local rings = {}
		for i = 1, 3 do
			rings[i] = S.part({ size = Vector3.new(0.15, 3.2, 3.2), shape = "Cylinder", color = c, neon = true, transp = 0.3, life = 1.1 })
		end
		S.anim(0.9, function(a)
			if not (u.alive and u.root) then
				return
			end
			local p = G.pos(u)
			for i = 1, 3 do
				local y = 3 - ((a * 3 + i / 3) % 1) * 6
				rings[i].CFrame = CFrame.new(p + UP * y) * CFrame.Angles(0, 0, math.pi / 2)
			end
		end)
		S.seq({ { 0.3, function()
			if u.alive and u.root then
				pick()
			end
		end } })

		-- la sagoma a quadretti che resta indietro
		local ghost = {}
		S.seq({
			{ 0.9, function()
				if not (dest and u.alive and u.root and S.alive(rec)) then
					return
				end
				local from = G.pos(u)
				start = S.ground(from)
				for i = 0, 3 do
					ghost[#ghost + 1] = S.part({ size = Vector3.new(1.8 - i * 0.2, 1.2, 1), pos = start + UP * (0.8 + i * 1.2), color = c, neon = true, transp = 0.45, life = 3 })
				end
				S.fx("blink", { c = c, from = from, to = dest + UP * 3 })
				local look = G.flatDir(dest, e and G.pos(e) or dest + dir)
				u.root.CFrame = CFrame.lookAt(dest + UP * 3, dest + UP * 3 + look)
				S.flash(dest + UP * 2, WHITE, 6)
				S.say(u.model, "CUCU'!", c, 0.9)
				-- scossa d'arrivo (il cerchio si vedeva da 0,6 s)
				S.hit(u, dest, 5, 5 * k, { knock = 25, stun = 0.6, fx = item.fx, bag = rec })
				-- la sagoma conta e poi implode
				S.show("count", start + UP * 4, { n = 2, tx = "BZAM!", c = c })
				S.warn(start, 7, 1.6, c)
			end },
			{ 1.8, function()
				for i = 1, #ghost do
					local g = ghost[i]
					if g.Parent then
						g.Transparency = (i % 2 == 0) and 0.2 or 0.7
					end
				end
				S.fx("vortex", { pos = start, r = 7, c = c, time = 0.6 })
				if u.alive then
					local list = G.targets(u.team, start, 9)
					for i = 1, #list do
						G.knock(list[i].u, G.flatDir(G.pos(list[i].u), start) * 30)
					end
				end
			end },
			{ 2.5, function()
				for i = 1, #ghost do
					S.remove(ghost[i])
				end
				if u.alive and S.alive(rec) then
					S.boom(u, start + UP, 7, 9 * k, { fx = item.fx, knock = 50, c = c, bag = rec })
					S.show("props", start + UP * 2, { c = c, n = 8, mode = "cube" })
				end
			end },
		})
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 3.2
			rec.expires = G.now() + 3.2
			run(rec, dir or S.dir(S.owner(rec)))
		end,
	}
end

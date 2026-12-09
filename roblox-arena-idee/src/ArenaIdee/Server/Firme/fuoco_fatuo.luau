-- FUOCO FATUO (stella G, evocazione): le lucine volano e bruciano come sempre. Ogni tanto una si ferma
-- davanti al nemico e lo chiama con una vocina ("DI QUA... DI QUA..."): lui la segue incantato, a passetti,
-- verso una corona di fiammelle blu che si accende per terra li' accanto (l'avviso). Quando la lucina ci
-- arriva le fiammelle si chiudono e divampano: "FUOCHERELLO!", e chi c'e' dentro brucia e gira confuso.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local BLUE = Color3.fromRGB(90, 180, 255)

	local function lure(me, t, rec)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		-- le lucine fanno a turno: una corona alla volta
		if G.now() < (rec.fatuoTurn or 0) then
			return false
		end
		rec.fatuoTurn = G.now() + 3.5
		local item = rec.item
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[1] or BLUE)
		local tp = S.ground(G.pos(t))
		local away = G.flatDir(G.pos(me), tp)
		local side = Vector3.new(-away.Z, 0, away.X)
		if math.random() < 0.5 then
			side = -side
		end
		local pit = S.ground(tp + side * 3)
		S.hold(me, 1.8)
		S.say(model, "DI QUA... DI QUA...", c, 1.2)
		S.status(t, "charm", 1, 1, me)
		S.warn(pit, 4, 1.2, c)
		local orb = S.part({ shape = "Ball", size = Vector3.new(1.2, 1.2, 1.2), color = c, neon = true, transp = 0.2, life = 2 })
		local flames = {}
		for i = 1, 6 do
			flames[i] = S.part({ size = Vector3.new(0.6, 0.6, 0.6), color = (i % 2 == 0) and c or (item.colors[2] or c), neon = true, transp = 0.3, life = 2.2 })
		end
		local function crown(r, h, spin)
			for i = 1, 6 do
				local fl = flames[i]
				if fl.Parent then
					local ang = i * math.pi / 3 + spin
					local hh = h + math.sin(spin * 7 + i) * 0.25
					fl.Size = Vector3.new(0.6, hh, 0.6)
					fl.CFrame = CFrame.new(pit + Vector3.new(math.cos(ang), 0, math.sin(ang)) * r + UP * (hh / 2))
				end
			end
		end
		S.anim(1.2, function(a, dt)
			if orb.Parent then
				orb.CFrame = CFrame.new(tp:Lerp(pit, a) + UP * (3 + math.sin(a * 14) * 0.6))
			end
			crown(4, 0.6 + a, a * 3)
			-- il nemico incantato segue la lucina a passetti
			if t.alive and S.alive(rec) then
				local d = pit - G.pos(t)
				d = Vector3.new(d.X, 0, d.Z)
				if d.Magnitude > 1 then
					G.pull(t, d.Unit * math.min(d.Magnitude, 6 * dt))
				end
			end
		end)
		S.seq({
			{ 1.2, function()
				if not S.alive(rec) then
					return
				end
				-- la corona si chiude e divampa
				S.anim(0.3, function(a)
					crown(4 - 2.5 * a, 1.6 + 3 * a, 3 + a * 6)
				end, function()
					for i = 1, 6 do
						S.fade(flames[i], 0.5)
					end
				end)
				if orb.Parent then
					S.fx("pop", { c = c, pos = orb.Position, r = 2 })
					S.remove(orb)
				end
				S.fx("geyser", { c = c, pos = pit, r = 3 })
				S.show("label", pit + UP * 5, { tx = "FUOCHERELLO!", c = c })
				local _, list = S.hit(me, pit, 4, 9 * k, { knock = 12, up = 8, burn = 1.5, fx = item.fx, bag = rec })
				for i = 1, #list do
					S.status(list[i].u, "confuse", 1.2, 1, me)
					S.show("glyphs", list[i].u, { tx = "?", c = c, n = 4, mode = "orbit", dur = 1.2 })
				end
				if #list == 0 and model.Parent then
					S.say(model, "UFFA, SCAPPATO!", c, 0.8)
				end
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6,
				range = 22,
				pause = 1.6,
				fn = function(me, t)
					return lure(me, t, rec)
				end,
			}
		end,
	}
end

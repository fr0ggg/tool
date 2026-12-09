-- PAPA' (stella C): arriva salutando: "CIAO CAMPIONE!". Resta davanti a te come sempre, ma ogni tanto
-- alza il dito e racconta una battuta terribile (il fumetto si scrive lettera per lettera). Silenzio...
-- poi la risposta, e lui ride da solo ("AH AH! CAPITA?"). Un cerchio grigio si allarga: chi resta
-- dentro sbadiglia e si addormenta dalla noia (ZZZ). Intanto papa' tira fuori il barbecue: il coperchio
-- si apre, il fumo sale, la carbonella diventa rossa e sulla riga davanti si accendono i cerchi.
-- "FIAMMATA!": una vampata di fuoco esce dalla griglia e sveglia di colpo chi dormiva.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREY = Color3.fromRGB(190, 190, 205)
	local DAD = Color3.fromRGB(120, 180, 255)
	local IRON = Color3.fromRGB(45, 45, 50)
	local COAL = Color3.fromRGB(255, 90, 30)
	local FIRE = Color3.fromRGB(255, 150, 40)

	local JOKES = {
		{ "PERCHE' IL LIBRO DI MATEMATICA E' TRISTE?", "HA TROPPI PROBLEMI!" },
		{ "COME SI CHIAMA UN BOOMERANG CHE NON TORNA?", "UN BASTONE!" },
		{ "COSA FA UN PESCE IN UFFICIO?", "NUOTA... NEL LAVORO!" },
		{ "SAI PERCHE' LO SCHELETRO NON LITIGA MAI?", "NON HA FEGATO!" },
	}

	local function jokeAndGrill(me, t, rec, idx)
		local model = me.model
		if not (model and model.Parent and t and t.alive and S.alive(rec)) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local fire = G.fxColor(item.fx, FIRE)
		local R = 10 * math.clamp(item.size or 1, 0.8, 1.5)
		S.hold(me, 3.8)
		local dir = G.flatDir(me.pos, G.pos(t))
		me.facing = dir
		local joke = JOKES[(idx - 1) % #JOKES + 1]
		local fdir = dir

		-- 1) il dito alzato e la domanda
		S.pose(model, "ArmR", CFrame.Angles(math.rad(160), 0, 0), 0.3)
		S.show("bubble", me, { tx = joke[1], c = DAD, dur = 1.2 })

		-- 2) il barbecue davanti a lui (corpo, gambe, carbonella, coperchio)
		local gp = S.ground(me.pos + dir * 3.5)
		local body = S.part({ size = Vector3.new(2.6, 1, 1.6), cf = S.face(gp + UP * 2.2, dir), color = IRON, mat = "Metal", life = 4 })
		local legs = {
			S.part({ size = Vector3.new(0.2, 1.7, 0.2), cf = S.face(gp + UP * 0.85, dir) * CFrame.new(-1, 0, 0), color = IRON, life = 4 }),
			S.part({ size = Vector3.new(0.2, 1.7, 0.2), cf = S.face(gp + UP * 0.85, dir) * CFrame.new(1, 0, 0), color = IRON, life = 4 }),
		}
		local coal = S.part({ size = Vector3.new(2.3, 0.15, 1.3), cf = S.face(gp + UP * 2.75, dir), color = Color3.fromRGB(60, 40, 35), life = 4 })
		local lid = S.lid(body, { size = Vector3.new(2.6, 0.25, 1.6), pos = Vector3.new(0, 0.62, 0), hinge = Vector3.new(0, 0, 0.8), color = IRON, deg = 100 })
		S.fx("build", { pos = gp, r = 2, c = IRON })
		S.remove(lid.part, 4)

		S.seq({
			-- 3) la risposta e la risata solitaria
			{ 1.3, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, joke[2], DAD, 1.2)
				S.pose(model, "ArmR", CFrame.new(), 0.3)
				S.pose(model, "Head", CFrame.Angles(math.rad(-20), 0, 0), 0.2)
				S.warn(S.ground(me.pos), R, 0.8, GREY)
				S.show("ring", me.pos, { c = GREY, r = R, n = 2 })
				lid:open(0.4)
				S.show("smoke", gp + UP * 3.5, { c = GREY, n = 5 })
			end },
			-- 4) chi e' nel cerchio si addormenta dalla noia
			{ 2.1, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "AH AH! CAPITA?", DAD, 1)
				S.pose(model, "Head", CFrame.new(), 0.2)
				local list = G.targets(me.team, me.pos, R)
				for i = 1, math.min(#list, 4) do
					local o = list[i].u
					S.status(o, "sleep", 1.2, 1, me)
					S.show("glyphs", o, { tx = "Z", c = GREY, mode = "rise", n = 4, dur = 1.4 })
				end
				if #list > 0 then
					S.show("label", me.pos + UP * 6, { tx = "CHE NOIA...", c = GREY })
				end
				coal.Color = COAL
				coal.Material = Enum.Material.Neon
				-- riga della vampata: la griglia si gira verso il nemico e la mira si blocca qui
				if t.alive and (G.pos(t) - gp).Magnitude < 14 then
					fdir = G.flatDir(gp, G.pos(t))
				end
				S.warn(S.ground(gp + fdir * 3.5), 3.5, 0.75, fire)
				S.warn(S.ground(gp + fdir * 8), 3.5, 0.75, fire)
				S.pose(model, "ArmL", CFrame.Angles(math.rad(80), 0, 0), 0.3)
			end },
			-- 5) FIAMMATA!
			{ 2.85, function()
				if not (me.alive and S.alive(rec)) then
					return
				end
				S.say(model, "FIAMMATA!", fire, 1)
				S.fx("cone", { c = fire, dir = fdir, from = gp + UP * 2.8, range = 11 })
				S.fx("blast", { pos = gp + fdir * 5 + UP, r = 4, c = fire })
				local n = S.cone(me, gp, fdir, 11, 60, 10 * k, { knock = 28, burn = 1.5, fx = item.fx, bag = rec })
				print("DBG papa", n, t.alive, (G.pos(t) - gp).Magnitude, G.flatDir(gp, G.pos(t)):Dot(fdir), tostring(t.invulnerable), t.hp, rec.sceneDmg, k)
				if n > 0 then
					S.show("label", gp + fdir * 6 + UP * 4, { tx = "SVEGLIA!", c = fire })
				end
			end },
			-- 6) spegne e chiude
			{ 3.5, function()
				lid:close(0.3)
				S.show("smoke", gp + UP * 3, { c = GREY, n = 3 })
				if model.Parent then
					S.pose(model, "ArmL", CFrame.new(), 0.3)
				end
			end },
			{ 3.8, function()
				local all = { body, legs[1], legs[2], coal, lid.part }
				for i = 1, #all do
					if all[i].Parent then
						S.fade(all[i], 0.25)
					end
				end
			end },
		})
		return true
	end

	return {
		onSpawn = function(rec)
			for _, me in ipairs(rec.units) do
				if me.alive and me.model then
					S.say(me.model, "CIAO CAMPIONE!", DAD, 1.3)
					S.pose(me.model, "ArmR", CFrame.Angles(math.rad(165), 0, math.rad(15)), 0.3)
					G.after(1.1, function()
						if me.model and me.model.Parent then
							S.pose(me.model, "ArmR", CFrame.new(), 0.3)
						end
					end, "papa saluto")
				end
			end
		end,
		onUnit = function(u, rec)
			local n = 0
			u.special = {
				every = 8,
				range = 16,
				pause = 3.5,
				next = G.now() + 1.5,
				fn = function(me, t)
					n = n + 1
					return jokeAndGrill(me, t, rec, n)
				end,
			}
		end,
	}
end

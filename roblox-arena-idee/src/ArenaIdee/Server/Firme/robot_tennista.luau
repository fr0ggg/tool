-- ROBOT TENNISTA (stella S, shoot): le cinque palle a raffica restano. Al primo colpo e poi ogni quattro la
-- macchina lanciapalle si mette a fare l'arbitro di se stessa: attorno al nemico si disegnano le righe del
-- campo e partono due servizi... "FUORI!" di un pelo dietro, "FUORI!" di un pelo di lato (ogni pallina ha il
-- suo cerchio). La macchina sbuffa, "GRRR... RICALIBRO!", gira l'antenna e spara una PALLONA gigante che
-- cade dritta in mezzo al campo, sul nemico: "DENTRO!!!", e lo fa rimbalzare in aria.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local GREEN = Color3.fromRGB(40, 150, 80)
	local BALL = Color3.fromRGB(220, 245, 60)
	local LINE = Color3.fromRGB(250, 250, 250)

	local function match(ps, item, w)
		local u = ps.unit
		local e = u and u.alive and u.root and S.enemy(u, 50)
		if not e then
			return
		end
		w.anT = G.now() + 3.2
		local k = S.mul(item)
		local bag = { item = item }
		local cG = item.colors[1] or GREEN
		local cB = item.colors[2] or BALL
		local c = G.fxColor(item.fx, cB)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local sd = Vector3.new(-d.Z, 0, d.X)
		local L = 3.3
		local M = S.ground(G.pos(u) - sd * 3.5)
		local f = S.face(M, d)
		local box = S.part({ size = Vector3.new(2, 2.6, 2), color = cG, mat = "Metal", cf = f * CFrame.new(0, 1.3, 0), life = L })
		local tube = S.part({ shape = "Cylinder", size = Vector3.new(1.8, 0.9, 0.9), color = Color3.fromRGB(60, 60, 65), mat = "Metal", cf = f * CFrame.new(0, 3, -0.6) * CFrame.Angles(0, math.pi / 2, 0) * CFrame.Angles(0, 0, 0.6), life = L })
		local ant = S.part({ size = Vector3.new(0.15, 1.6, 0.15), color = LINE, cf = f * CFrame.new(0.7, 3.4, 0.6), life = L })
		local mouth = f * CFrame.new(0, 3.6, -1.3)
		-- le righe del campo attorno al nemico
		local lines = {
			{ Vector3.new(6, 0.1, 0.25), P + d * 2.6 },
			{ Vector3.new(6, 0.1, 0.25), P - d * 2.6 },
			{ Vector3.new(0.25, 0.1, 5.2), P + sd * 2.6 },
			{ Vector3.new(0.25, 0.1, 5.2), P - sd * 2.6 },
		}
		for i = 1, 4 do
			S.part({ size = lines[i][1], color = LINE, neon = true, transp = 0.2, cf = S.face(lines[i][2] + UP * 0.08, d), life = L })
		end
		S.say(box, "BIP! ARBITRO IO!", c, 0.7)
		local function serve(t0, to, size, arc, warnR, tx, dmg, up)
			G.after(t0, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.warn(to, warnR, 0.55, (size > 2) and cB or LINE)
				local b = S.part({ shape = "Ball", size = Vector3.new(size, size, size), color = cB, mat = "Fabric", life = 1.6 })
				S.fx("muzzle", { c = cB, pos = mouth.Position })
				S.fly(b, mouth.Position, to + UP * (size / 2), 0.55, arc, function()
					if u.alive and w.item == item then
						S.show("label", to + UP * (3 + size), { tx = tx, c = (size > 2) and c or LINE, size = (size > 2) and 1.4 or 0.8 })
						S.hit(u, to, warnR, dmg * k, { knock = (size > 2) and 14 or 4, up = up, fx = item.fx, bag = bag })
					end
					S.fly(b, to + UP * (size / 2), to + d * 6 + UP * (size / 2), 0.5, size * 2, function()
						S.fade(b, 0.2)
					end)
				end, 2)
			end, "tennista servizio")
		end
		serve(0.35, P + d * 3, 1, 7, 3.4, "FUORI!", 2, 0)
		serve(0.95, P + sd * 3, 1, 7, 3.4, "FUORI! DI UN PELO!", 2, 0)
		S.seq({
			{ 1.6, function()
				if not (u.alive and w.item == item) then
					return
				end
				S.say(box, "GRRR... RICALIBRO!", Color3.fromRGB(255, 90, 70), 0.7)
				S.show("smoke", box.Position + UP * 2, { c = Color3.fromRGB(230, 230, 230), n = 6 })
				local base = ant.CFrame
				S.anim(0.5, function(a)
					ant.CFrame = base * CFrame.Angles(0, a * 18, 0)
					box.CFrame = f * CFrame.new(math.sin(a * 50) * 0.15, 1.3, 0)
				end)
			end },
		})
		serve(2.15, P, 3.6, 16, 4.2, "DENTRO!!!", 8, 22)
		S.seq({
			{ 2.95, function()
				S.fade(box, 0.3)
				S.fade(tube, 0.3)
				S.fade(ant, 0.3)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 4 ~= 1 or G.now() < (w.anT or 0) then
				return
			end
			match(ps, item, w)
		end,
	}
end

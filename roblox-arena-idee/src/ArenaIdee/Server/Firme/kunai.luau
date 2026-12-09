-- KUNAI (stella D, arma): i lanci normali restano. Al primo lancio e poi ogni terzo il kunai parte con un
-- BIGLIETTO legato al nastro rosso: sfreccia accanto al nemico (il cerchio e' l'avviso) e il foglietto gli si
-- appiccica dietro la schiena. C'e' scritto "SPINGIMI!". "SE LO DICE LUI...": il foglietto si apre, si apre,
-- e diventa una MANO DI CARTA gigante che gli da' una bella spinta, "SPINTA!". Poi la mano si accartoccia.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local STEEL = Color3.fromRGB(170, 175, 190)
	local PAPER = Color3.fromRGB(250, 248, 235)

	local function note(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return false
		end
		local aim = S.aim(u, ps.aim, 45)
		local foe = G.nearestEnemy(u.team, aim, 14) or S.enemy(u, 40)
		if not foe then
			return false
		end
		local k = S.mul(item)
		local c = G.fxColor(item.fx, item.colors[3] or Color3.fromRGB(230, 50, 50))
		item.ready = math.max(item.ready or 0, G.now() + 2.2)
		local P = S.ground(G.pos(foe))
		local dir = G.flatDir(G.pos(u), P)
		if dir.Magnitude < 0.1 then
			dir = S.dir(u, ps.aim)
		end
		local L = 2.8
		local kn = S.part({ size = Vector3.new(0.25, 0.25, 1.8), color = item.colors[1] or STEEL, mat = "Metal", life = 1.2 })
		local tag = S.part({ size = Vector3.new(0.9, 1.2, 0.08), color = PAPER, mat = "Fabric", life = L })
		-- la mano di carta: palmo, quattro dita e il pollice (nascosti finche' non si apre)
		local hand = { S.part({ size = Vector3.new(2.6, 2.8, 0.15), color = PAPER, mat = "Fabric", transp = 1, life = L }) }
		for i = 1, 5 do
			hand[i + 1] = S.part({ size = Vector3.new(0.55, 1.6, 0.15), color = PAPER, mat = "Fabric", transp = 1, life = L })
		end
		-- stuck = il foglietto e' attaccato alla schiena; open = mano aperta (0..1); push = spinta in avanti
		local st = { stuck = false, open = 0, push = 0, at = P, crumple = 0 }
		S.loop(function(dt, t)
			if not tag.Parent then
				return false
			end
			if st.stuck then
				local fp = (foe.alive and G.pos(foe)) or st.at
				st.at = fp
				local back = fp - dir * 0.7 + UP * 1.2
				tag.CFrame = CFrame.lookAt(back, back + dir) * CFrame.Angles(0, 0, math.sin(t * 9) * 0.08)
			end
			if st.open > 0 then
				local s = st.open * (1 - st.crumple * 0.85)
				local o = Vector3.new(st.at.X, S.ground(st.at).Y, st.at.Z) - dir * (2.4 - 2.2 * st.push) + UP * 2.4
				local cf = CFrame.lookAt(o, o + dir)
				hand[1].Size = Vector3.new(2.6, 2.8, 0.15) * s + Vector3.new(0.05, 0.05, 0.05)
				hand[1].CFrame = cf
				for i = 1, 4 do
					hand[i + 1].Size = Vector3.new(0.55, 1.6, 0.15) * s + Vector3.new(0.05, 0.05, 0.05)
					hand[i + 1].CFrame = cf * CFrame.new((-1 + (i - 1) * 0.66) * s, 2.1 * s, 0) * CFrame.Angles(0, 0, (i - 2.5) * -0.08)
				end
				hand[6].Size = Vector3.new(0.55, 1.4, 0.15) * s + Vector3.new(0.05, 0.05, 0.05)
				hand[6].CFrame = cf * CFrame.new(1.6 * s, 0.3 * s, 0) * CFrame.Angles(0, 0, -0.9)
			end
			return u.alive
		end, L)
		S.warn(P, 3, 0.6, c)
		local from = u.root.Position + UP * 0.8 + dir * 1.5
		local past = P + dir * 6 + UP * 1
		local seen = {}
		S.seq({
			{ 0.4, function()
				if not (u.alive and u.root) then
					return
				end
				-- il kunai sfreccia accanto a lui col biglietto
				S.anim(0.22, function(a)
					local p = from:Lerp(past, a)
					if kn.Parent then
						kn.CFrame = CFrame.lookAt(p, p + dir)
					end
					if not st.stuck and tag.Parent then
						tag.CFrame = CFrame.lookAt(p - dir * 1.2, p) * CFrame.Angles(0, 0, a * 8)
					end
				end)
			end },
			{ 0.5, function()
				if not u.alive then
					return
				end
				S.sweep(u, from, past, 2.2, 3 * k, { knock = 2, fx = item.fx, bag = w }, seen)
			end },
			{ 0.55, function()
				st.stuck = true
				S.say(tag, "SPINGIMI!", c, 0.9)
				if foe.alive then
					S.status(foe, "slow", 1.2, 1, u)
				end
			end },
			{ 1.1, function()
				if not u.alive then
					return
				end
				S.say(u.model, "SE LO DICE LUI...", c, 0.6)
				st.stuck = false
				S.fade(tag, 0.2)
				for i = 1, 6 do
					hand[i].Transparency = 0
				end
				S.anim(0.3, function(a)
					st.open = S.ease.back(a)
				end)
				S.warn(S.ground(st.at), 3.4, 0.6, c)
			end },
			{ 1.7, function()
				if not u.alive then
					return
				end
				local Q = S.ground(st.at)
				S.anim(0.12, function(a)
					st.push = a
				end)
				S.show("label", Q + UP * 5, { tx = "SPINTA!", c = c, size = 1.3 })
				S.hit(u, Q, 3.4, 8 * k, { knock = 32, up = 6, fx = item.fx, bag = w })
			end },
			{ 2.1, function()
				S.anim(0.3, function(a)
					st.crumple = a
				end)
				for i = 1, 6 do
					S.fade(hand[i], 0.4)
				end
			end },
		})
		return true
	end

	return {
		route = "weapon",
		replaceUse = function(ps, item, w)
			if not w or (w.n or 1) % 3 ~= 1 then
				return false
			end
			return note(ps, item, w)
		end,
	}
end

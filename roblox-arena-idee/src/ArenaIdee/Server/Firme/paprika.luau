-- PAPRIKA (stella T, strike): la manciata di paprika lanciata a cono resta (piccante si', fuoco no). In piu'
-- la polvere rossa si raccoglie in un BATUFFOLO di paprika con gli occhietti che galleggia fino al nemico e
-- gli fa le coccole a modo suo: lo urta, "PUF!", e a ogni urto si gonfia di piu' (cerchio d'avviso ogni volta).
-- Al terzo e' grosso come un pallone: "TROPPA PAPRIKA..." e scoppia in un polverone rosso, "POOOF!", che lo
-- sbalza e lo lascia a girare a vuoto con la scritta "HOT!" che gli balla attorno.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local RED = Color3.fromRGB(210, 45, 30)
	local ORANGE = Color3.fromRGB(240, 120, 40)
	local BLACK = Color3.fromRGB(25, 20, 20)

	-- piccante si', bollente no: niente fuoco nel comportamento normale
	local function cool(item)
		local c = {}
		for key, v in pairs(item) do
			c[key] = v
		end
		local fx = {}
		for name, v in pairs(item.fx or {}) do
			if name ~= "fire" and name ~= "burn" then
				fx[name] = v
			end
		end
		c.fx = fx
		return c
	end

	return {
		route = "custom",
		custom = function(rec, spot, dir)
			rec.life = 4.2
			rec.expires = G.now() + 4.2
			local u = S.owner(rec)
			if not (u and u.alive and u.root) then
				return
			end
			local item = rec.item
			local soft = cool(item)
			pcall(S.base, u, soft, { pos = spot }, rec.ps)
			G.after(0.25, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				local k = S.mul(item)
				local cR = item.colors[1] or RED
				local cO = item.colors[2] or ORANGE
				local c = G.fxColor(soft.fx, cR)
				local e = S.enemy(u, 60)
				local P = S.ground(e and G.pos(e) or (G.pos(u) + dir * 14))
				local L = 3.8
				local puff = S.part({ shape = "Ball", size = Vector3.new(3, 3, 3), color = cR, mat = "Sand", transp = 0.15, life = L })
				local eyes = {}
				for i = 1, 2 do
					eyes[i] = S.part({ shape = "Ball", size = Vector3.new(0.5, 0.5, 0.5), color = BLACK, life = L })
				end
				local st = { s = 1, pos = G.pos(u) + UP * 3, bump = 0 }
				S.loop(function(dt, t)
					if not puff.Parent then
						return false
					end
					local goal = P + UP * (4 + st.s * 0.8)
					st.pos = st.pos:Lerp(goal, math.min(1, dt * 5))
					local d = G.flatDir(st.pos, G.pos(u))
					local at = st.pos + UP * math.sin(t * 5) * 0.4 - UP * st.bump * 2.5
					local sz = 3 * st.s
					puff.Size = Vector3.new(sz, sz * (1 - 0.15 * st.bump), sz)
					puff.CFrame = CFrame.new(at)
					local sd = Vector3.new(-d.Z, 0, d.X)
					for i = 1, 2 do
						local s = (i == 1) and -1 or 1
						eyes[i].CFrame = CFrame.new(at + d * sz * 0.45 + sd * s * sz * 0.17 + UP * sz * 0.12)
					end
					return S.alive(rec)
				end, L)
				local function bump(n, r, dmg)
					if e and e.alive and (G.pos(e) - P).Magnitude < 7 then
						P = S.ground(G.pos(e))
					end
					S.warn(P, r, 0.6, c)
					G.after(0.6, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						S.anim(0.25, function(a)
							st.bump = math.sin(a * math.pi)
						end)
						S.show("smoke", P + UP * 2, { c = cR, n = 3 + n })
						S.show("label", P + UP * (5 + n), { tx = "PUF!", c = cO, size = 0.8 + n * 0.15 })
						S.hit(u, P, r, dmg * k, { knock = 6, fx = soft.fx, bag = rec })
						local s0 = st.s
						S.anim(0.3, function(a)
							st.s = s0 + 0.45 * S.ease.back(a)
						end)
					end, "paprika urto")
				end
				S.say(puff, "PUF?", cO, 0.6)
				S.seq({
					{ 0.3, function()
						bump(1, 3.6, 3)
					end },
					{ 1.0, function()
						bump(2, 4, 3)
					end },
					{ 1.7, function()
						S.say(puff, "TROPPA PAPRIKA...", cO, 0.8)
						S.warn(P, 6, 0.8, c)
					end },
					{ 2.5, function()
						if not (S.alive(rec) and u.alive) then
							return
						end
						puff.Transparency = 1
						eyes[1].Transparency = 1
						eyes[2].Transparency = 1
						S.fx("poof", { c = cR, pos = P + UP * 2, r = 6 })
						S.show("smoke", P + UP * 2, { c = cR, n = 10, r = 6 })
						S.show("label", P + UP * 7, { tx = "POOOF!", c = cR, size = 1.4 })
						local _, list = S.hit(u, P, 6, 8 * k, { knock = 20, up = 10, fx = soft.fx, bag = rec })
						for _, o in ipairs(list or {}) do
							S.status(o.u, "confuse", 1.6, 1, u)
							S.show("glyphs", o.u, { tx = "HOT!", c = cO, n = 3, mode = "orbit", dur = 1.4 })
						end
					end },
				})
			end, "paprika")
		end,
	}
end

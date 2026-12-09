-- PIZZICOTTO (stella J, melee): i pizzicotti a raffica restano. Ogni tanto sopra il nemico scende una
-- MANONA con pollice e indice aperti che fa "ZIC! ZIC!" a vuoto per prendere la mira (il cerchio a terra).
-- Poi lo pizzica davvero, "AHIA!", e lo tira su come un pizzico di sale sopra la pentola... "UN PIZZICO
-- DI...": le dita si strofinano, "...SALE!", e lo lasciano ricadere tra una pioggia di granelli bianchi
-- che lo rallenta.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKIN = Color3.fromRGB(240, 190, 160)
	local NAIL = Color3.fromRGB(255, 200, 210)
	local SALT = Color3.fromRGB(250, 250, 255)

	local function pinch(ps, item, w)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 40)
		if not e then
			return
		end
		local k = S.mul(item)
		local cS = item.colors[2] or SKIN
		local c = G.fxColor(item.fx, NAIL)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = S.dir(u, ps.aim)
		end
		local L = 2.9
		local palm = S.part({ size = Vector3.new(3, 1, 2.6), color = cS, life = L })
		local thumb = S.part({ size = Vector3.new(0.9, 2.4, 0.9), color = cS, life = L })
		local index = S.part({ size = Vector3.new(0.9, 3, 0.9), color = cS, life = L })
		local nail = S.part({ size = Vector3.new(0.7, 0.5, 0.2), color = NAIL, life = L })
		local st = { y = 15, open = 1, rub = 0 }
		S.loop(function(dt, t)
			if not palm.Parent then
				return false
			end
			local base = S.face(P + UP * st.y, d)
			palm.CFrame = base
			local ang = 0.15 + 0.45 * st.open
			local r = math.sin(t * 40) * 0.25 * st.rub
			thumb.CFrame = base * CFrame.new(0, -0.3, 1) * CFrame.Angles(-ang + r, 0, 0) * CFrame.new(0, -1.2, 0)
			local ic = base * CFrame.new(0, -0.3, -1) * CFrame.Angles(ang - r, 0, 0) * CFrame.new(0, -1.5, 0)
			index.CFrame = ic
			nail.CFrame = ic * CFrame.new(0, -1.1, -0.5)
			return true
		end, L)
		S.anim(0.35, function(a)
			st.y = 15 - 8 * S.ease.out(a)
		end)
		S.warn(P, 3.5, 0.95, c)
		local function snip(t0)
			S.seq({
				{ t0, function()
					S.anim(0.08, function(a)
						st.open = 1 - a
					end, function()
						S.show("label", P + UP * 9, { tx = "ZIC!", c = NAIL, size = 0.7 })
						S.anim(0.12, function(a)
							st.open = a
						end)
					end)
				end },
			})
		end
		snip(0.4)
		snip(0.65)
		local victim
		S.seq({
			{ 0.85, function()
				S.anim(0.1, function(a)
					st.y = 7 - 4.5 * a
				end)
			end },
			{ 0.95, function()
				st.open = 0
				if not u.alive then
					return
				end
				S.say(P + UP * 5, "AHIA!", NAIL, 0.6)
				local _, list = S.hit(u, P, 3.5, 5 * k, { knock = 0, up = 26, stun = 0.9, fx = item.fx, bag = w })
				victim = list[1] and list[1].u
				S.anim(0.5, function(a)
					st.y = 2.5 + 7 * S.ease.out(a)
				end)
			end },
			{ 1.35, function()
				st.rub = 1
				S.say(P + UP * 13, "UN PIZZICO DI...", cS, 0.6)
				S.warn(P, 4, 0.6, SALT)
			end },
			{ 1.95, function()
				st.rub = 0
				S.anim(0.12, function(a)
					st.open = a
				end)
				if not u.alive then
					return
				end
				S.show("label", P + UP * 8, { tx = "...SALE!", c = SALT, size = 1.2 })
				S.show("glyphs", P + UP * 8, { tx = ".:", c = SALT, n = 14 })
				S.show("sparkle", P + UP * 2, { c = SALT, n = 10, r = 3 })
				S.hit(u, P, 4, 5 * k, { knock = 12, slow = 1.6, fx = item.fx, bag = w })
				if victim and victim.alive then
					S.status(victim, "slow", 1.6, 0.5, u)
				end
			end },
			{ 2.3, function()
				S.anim(0.4, function(a)
					st.y = 9.5 + 8 * a
				end)
				S.fade(palm, 0.4)
				S.fade(thumb, 0.4)
				S.fade(index, 0.4)
				S.fade(nail, 0.4)
			end },
		})
	end

	return {
		route = "weapon",
		onUse = function(ps, item, w)
			if not w or (w.n or 1) % 8 ~= 1 or G.now() - (w.pizT or -10) < 3.5 then
				return
			end
			w.pizT = G.now()
			pinch(ps, item, w)
		end,
	}
end

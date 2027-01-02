-- VACANZE (stella T, buff): sei in vacanza, ti rilassi, rigeneri e niente ti preoccupa, come sempre. In piu'
-- lanci al nemico un dischetto piatto che atterra ai suoi piedi: e' una TENDA ISTANTANEA da campeggio!
-- Trema (il cerchio e' l'avviso) e "POP!" si apre di scatto a cupola attorno a lui, "ZIIIP!", chiusa.
-- Poi arriva la parte piu' difficile di ogni vacanza: richiuderla. La tenda si attorciglia e si ribella,
-- "NON ENTRA NELLA SACCA!", e alla fine sputa fuori il nemico per aria con uno "SBOING!".
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local SKY = Color3.fromRGB(110, 190, 245)
	local WHITE = Color3.fromRGB(245, 245, 245)
	local DARK = Color3.fromRGB(40, 60, 90)
	local YEL = Color3.fromRGB(255, 210, 60)

	local function go(ps, item)
		local u = ps.unit
		if not (u and u.alive and u.root) then
			return
		end
		local e = S.enemy(u, 55)
		if not e then
			return
		end
		local k = S.mul(item)
		local bag = { item = item }
		local cT = item.colors[1] or SKY
		local cW = item.colors[2] or WHITE
		local c = G.fxColor(item.fx, cT)
		local P = S.ground(G.pos(e))
		local d = G.flatDir(G.pos(u), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local L = 3.4
		local disc = S.part({ shape = "Cylinder", size = Vector3.new(0.4, 3.2, 3.2), color = cT, mat = "Fabric", life = L })
		local A = G.pos(u) + UP * 2
		S.say(u.model, "BUONE VACANZE!", cW, 0.6)
		S.anim(0.5, function(a)
			local p = A:Lerp(P + UP * 0.3, a) + UP * 6 * 4 * a * (1 - a)
			disc.CFrame = CFrame.new(p) * CFrame.Angles(0, a * 20, math.pi / 2)
		end)
		local dome, door, top
		local st = { s = 0.05, tw = 0, sq = 1 }
		S.seq({
			{ 0.5, function()
				if not u.alive then
					return
				end
				S.warn(P, 4.5, 0.65, c)
				S.anim(0.6, function(a)
					disc.CFrame = CFrame.new(P + UP * 0.25) * CFrame.Angles(0, 0, math.pi / 2 + math.sin(a * 50) * 0.08)
				end)
			end },
			{ 1.15, function()
				if not u.alive then
					return
				end
				disc.Transparency = 1
				dome = S.part({ shape = "Ball", size = Vector3.new(1, 1, 1), color = cT, mat = "Fabric", life = L })
				door = S.part({ size = Vector3.new(2.4, 3, 0.3), color = DARK, mat = "Fabric", life = L })
				top = S.part({ shape = "Ball", size = Vector3.new(0.8, 0.8, 0.8), color = YEL, life = L })
				S.loop(function(dt, t)
					if not dome.Parent then
						return false
					end
					local s = st.s
					local tw = math.sin(t * 18) * st.tw
					local cf = S.face(P, d) * CFrame.Angles(0, tw, 0)
					dome.Size = Vector3.new(9 * s * (1 + 0.25 * st.tw * math.sin(t * 13)), 9 * s * st.sq, 9 * s)
					dome.CFrame = cf
					door.CFrame = cf * CFrame.new(0, 1.6 * s * st.sq, -4.25 * s)
					top.CFrame = cf * CFrame.new(0, 4.6 * s * st.sq, 0)
					return u.alive
				end, L)
				S.anim(0.18, function(a)
					st.s = 0.05 + 0.95 * S.ease.back(a)
				end)
				S.show("label", P + UP * 7, { tx = "POP!", c = cW, size = 1.3 })
				S.hit(u, P, 4.5, 6 * k, { stun = 1, knock = 4, fx = item.fx, bag = bag })
			end },
			{ 1.45, function()
				if door and door.Parent then
					S.say(door, "ZIIIP!", cW, 0.5)
					door.Color = cT
				end
			end },
			{ 1.9, function()
				if not (u.alive and dome) then
					return
				end
				S.say(P + UP * 8, "NON ENTRA NELLA SACCA!", cW, 0.8)
				S.warn(P, 4.5, 0.6, c)
				st.tw = 0.5
			end },
			{ 2.5, function()
				if not (u.alive and dome) then
					return
				end
				st.tw = 0
				S.anim(0.12, function(a)
					st.sq = 1 - 0.85 * a
				end)
				S.hit(u, P, 4.5, 6 * k, { up = 42, knock = 6, fx = item.fx, bag = bag })
				S.show("label", P + UP * 6, { tx = "SBOING!", c = YEL, size = 1.3 })
			end },
			{ 2.8, function()
				for _, p in ipairs({ dome, door, top, disc }) do
					if p and p.Parent then
						S.fade(p, 0.4)
					end
				end
			end },
		})
	end

	return {
		route = "power",
		onUse = function(ps, item, w)
			if w then
				return
			end
			G.after(0.2, function()
				go(ps, item)
			end, "vacanze")
		end,
	}
end

-- LIBRO POP UP (stella M, summon): il draghetto di carta piegata carica come sempre. Ogni tanto si ferma,
-- "GIRA PAGINA!", e sputa una pagina che si apre per terra sotto il nemico (il bordo e' l'avviso): sopra
-- c'e' disegnato un drago piatto piatto. "POP!": il drago di carta scatta in piedi dalla pagina e lancia
-- in aria chi c'e' sopra. Poi sbatte le ali di cartoncino, "FLAP!", con una folata che spinge via tutti,
-- e alla fine si ripiega sulla pagina, "FLOP.", che si richiude e svanisce.
return function(G, S)
	local UP = Vector3.new(0, 1, 0)
	local PAPER = Color3.fromRGB(245, 238, 215)
	local RED = Color3.fromRGB(200, 45, 45)

	local function popup(me, target, rec)
		local u = S.owner(rec)
		if not (S.alive(rec) and u and u.alive and me.alive and me.model and target and target.alive) then
			return false
		end
		local item = rec.item
		local k = S.mul(item)
		local cP = item.colors[1] or PAPER
		local cR = item.colors[2] or RED
		local c = G.fxColor(item.fx, cR)
		local model = me.model
		S.hold(me, 2.4)
		S.say(model, "GIRA PAGINA!", cR, 0.8)
		S.pose(model, "Jaw", CFrame.Angles(0.5, 0, 0), 0.15)
		local P = S.ground(G.pos(target))
		local d = G.flatDir(me.pos or G.pos(me), P)
		if d.Magnitude < 0.1 then
			d = Vector3.new(0, 0, -1)
		end
		local F = CFrame.lookAt(P, P + d)
		local L = 2.6
		local pages = {
			S.part({ size = Vector3.new(8, 0.15, 4.5), color = cP, mat = "Fabric", transp = 1, life = L }),
			S.part({ size = Vector3.new(8, 0.15, 4.5), color = cP, mat = "Fabric", transp = 1, life = L }),
		}
		-- pezzi del drago di carta: { size, x, y, wedge }
		local spec = {
			{ Vector3.new(3.6, 1.4, 0.12), 0, 1.6 },
			{ Vector3.new(0.7, 1.8, 0.12), 1.9, 2.6 },
			{ Vector3.new(1.7, 0.9, 0.12), 2.6, 3.5 },
			{ Vector3.new(0.12, 1.1, 2.2), -2.7, 1.4, true },
			{ Vector3.new(0.5, 1, 0.12), -1, 0.5 },
			{ Vector3.new(0.5, 1, 0.12), 1, 0.5 },
		}
		local bits = {}
		for i = 1, #spec do
			bits[i] = S.part({ shape = spec[i][4] and "Wedge" or nil, size = spec[i][1], color = cR, mat = "Fabric", transp = 1, life = L })
		end
		local wings = {
			S.part({ shape = "Wedge", size = Vector3.new(0.12, 2.2, 2.6), color = cP, mat = "Fabric", transp = 1, life = L }),
			S.part({ shape = "Wedge", size = Vector3.new(0.12, 2.2, 2.6), color = cP, mat = "Fabric", transp = 1, life = L }),
		}
		local st = { open = 0, flap = 0, close = 0 }
		S.loop(function(dt, t)
			if not pages[1].Parent then
				return false
			end
			pages[1].CFrame = F * CFrame.new(0, 0.08, -2.3)
			pages[2].CFrame = F * CFrame.new(0, 0.08, 2.3) * CFrame.new(0, 0, -2.3) * CFrame.Angles(-st.close * 2.9, 0, 0) * CFrame.new(0, 0, 2.3)
			local base = F * CFrame.new(0, 0.2, 0) * CFrame.Angles(-(1 - st.open) * math.pi / 2, 0, 0)
			for i = 1, #spec do
				local cf = base * CFrame.new(spec[i][2], spec[i][3], 0)
				if spec[i][4] then
					cf = cf * CFrame.Angles(0, math.pi / 2, 0)
				end
				bits[i].CFrame = cf
			end
			for j = 1, 2 do
				local sg = (j == 1) and 1 or -1
				wings[j].CFrame = base * CFrame.new(-0.2, 2.3, 0) * CFrame.Angles(sg * (0.25 + st.flap * 1.1), 0, 0) * CFrame.new(0, 1.1, 0) * CFrame.Angles(0, math.pi / 2, 0)
			end
			return S.alive(rec)
		end, L)
		G.after(0.15, function()
			for i = 1, 2 do
				pages[i].Transparency = 0
			end
			for i = 1, #bits do
				bits[i].Transparency = 0
			end
			wings[1].Transparency = 0
			wings[2].Transparency = 0
			S.warn(P, 4, 0.85, c)
			S.show("glyphs", P + UP * 2, { tx = "?", c = cR, n = 2 })
		end, "popup pagina")
		S.seq({
			{ 1.0, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.anim(0.15, function(a)
					st.open = S.ease.back(a)
				end)
				S.show("label", P + UP * 6, { tx = "POP!", c = cR, size = 1.3 })
				S.hit(u, P, 4, 8 * k, { knock = 6, up = 26, fx = item.fx, bag = rec })
				S.warn(P, 6.5, 0.6, c)
				S.pose(model, "Jaw", CFrame.new(), 0.2)
			end },
			{ 1.25, function()
				S.anim(0.4, function(a)
					st.flap = math.sin(a * math.pi * 2)
				end)
			end },
			{ 1.65, function()
				if not (S.alive(rec) and u.alive) then
					return
				end
				S.show("label", P + UP * 8, { tx = "FLAP!", c = cP, size = 1.1 })
				S.show("ring", P + UP * 2, { c = cP, r = 6.5 })
				S.hit(u, P, 6.5, 4 * k, { knock = 24, fx = item.fx, bag = rec })
			end },
			{ 1.95, function()
				S.show("label", P + UP * 4, { tx = "FLOP.", c = cP, size = 0.7 })
				S.anim(0.3, function(a)
					st.open = 1 - a
					st.close = a
				end)
			end },
			{ 2.3, function()
				for i = 1, #bits do
					S.fade(bits[i], 0.25)
				end
				S.fade(wings[1], 0.25)
				S.fade(wings[2], 0.25)
				S.fade(pages[1], 0.25)
				S.fade(pages[2], 0.25)
			end },
		})
		return true
	end

	return {
		onUnit = function(u, rec)
			u.special = {
				every = 6.5,
				range = 38,
				pause = 2.4,
				next = G.now() + 0.4,
				fn = function(me, t)
					return popup(me, t, rec)
				end,
			}
		end,
	}
end
